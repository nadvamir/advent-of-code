"""Bazel 9 (Bzlmod) build rules for Quoll using the pinned @quoll_toolchain.

Provides:
  - quoll_library: checks a Quoll module (no main required) and exports its
    transitive module graph for downstream targets.
  - quoll_binary: compiles a native Quoll executable from a main file (plus
    optional sibling root files) and its transitive quoll_library dependencies.
  - quoll_test: builds/runs a Quoll test natively or on the Q0 interpreter,
    verifying exit code and optional expected stdout.
  - quoll_fmt_test: verifies canonical `quoll fmt --check` formatting.
  - quoll_fmt_binary: runnable target that formats workspace .ql files in place.
"""

QuollModuleInfo = provider(
    doc = "Transitive module metadata for Quoll targets.",
    fields = {
        "module_name": "Import specifier string for this module (e.g. 'aoc' or 'pkg/mod').",
        "srcs": "Tuple of File objects belonging to this module.",
        "transitive_modules": "depset of structs(name, srcs) in topological order.",
    },
)

_LLVM_PATH_PREFIX = "/opt/homebrew/opt/llvm@21/bin:/opt/homebrew/opt/llvm/bin:/opt/homebrew/bin"

def _default_module_name(label):
    if not label.package:
        return label.name
    leaf = label.package.split("/")[-1]
    if label.name == leaf:
        return label.package
    return label.package + "/" + label.name

def _pick_entry(srcs, main_file):
    if main_file != None:
        return main_file
    for f in srcs:
        if f.basename == "main.ql":
            return f
    return srcs[0]

def _shell_quote(s):
    return "'" + s.replace("'", "'\\''") + "'"

def _collect_modules(deps):
    return depset(
        transitive = [dep[QuollModuleInfo].transitive_modules for dep in deps],
    )

def _write_manifest(ctx, name, entry, root_srcs, transitive_modules, use_short_path = False):
    lines = []
    seen_mods = {}
    for mod in transitive_modules.to_list():
        if mod.name in seen_mods:
            if seen_mods[mod.name] != mod.srcs:
                fail("Conflicting Quoll module_name '{}' provided by multiple targets".format(mod.name))
            continue
        seen_mods[mod.name] = mod.srcs
        for f in mod.srcs:
            p = f.short_path if use_short_path else f.path
            lines.append("{}={}".format(mod.name, p))
    for f in root_srcs:
        if f != entry:
            p = f.short_path if use_short_path else f.path
            lines.append("#root={}".format(p))
    manifest = ctx.actions.declare_file(name + ".quoll-modules")
    ctx.actions.write(
        output = manifest,
        content = "\n".join(lines) + ("\n" if lines else ""),
    )
    return manifest

def _dep_src_files(transitive_modules):
    files = []
    for mod in transitive_modules.to_list():
        for f in mod.srcs:
            files.append(f)
    return files

def _quoll_library_impl(ctx):
    srcs = ctx.files.srcs
    if not srcs:
        fail("quoll_library '{}' requires at least one source file in srcs".format(ctx.label.name))

    mod_name = ctx.attr.module_name if ctx.attr.module_name else _default_module_name(ctx.label)
    dep_modules = _collect_modules(ctx.attr.deps)
    entry = srcs[0]
    manifest = _write_manifest(ctx, ctx.label.name, entry, srcs, dep_modules, use_short_path = False)
    dep_files = _dep_src_files(dep_modules)
    stdlib_files = ctx.files._stdlib

    stamp = ctx.actions.declare_file(ctx.label.name + ".quollcheck")
    compiler = ctx.executable._compiler
    audit_files = [ctx.file.audit] if ctx.file.audit else []

    args = [compiler.path, "check", "--no-main", "--modules", manifest.path, entry.path]
    if ctx.file.audit:
        args.append(ctx.file.audit.path)
    cmd = " ".join([_shell_quote(a) for a in args]) + " && touch " + _shell_quote(stamp.path)

    ctx.actions.run_shell(
        inputs = depset(srcs + dep_files + stdlib_files + [manifest] + audit_files),
        tools = [compiler],
        outputs = [stamp],
        command = cmd,
        env = {
            "QUOLL_CACHE": "off",
        },
        mnemonic = "QuollCheck",
        progress_message = "Checking Quoll library %s (%s)" % (ctx.label, mod_name),
    )

    own = struct(name = mod_name, srcs = tuple(srcs))
    transitive = depset(direct = [own], transitive = [dep_modules])
    return [
        DefaultInfo(files = depset([stamp])),
        QuollModuleInfo(
            module_name = mod_name,
            srcs = tuple(srcs),
            transitive_modules = transitive,
        ),
    ]

quoll_library = rule(
    implementation = _quoll_library_impl,
    attrs = {
        "srcs": attr.label_list(
            allow_files = [".ql"],
            mandatory = True,
            doc = "Quoll source files belonging to this module.",
        ),
        "module_name": attr.string(
            default = "",
            doc = "Import name for this module (defaults to package path).",
        ),
        "deps": attr.label_list(
            providers = [QuollModuleInfo],
            doc = "Other quoll_library targets imported by this library.",
        ),
        "audit": attr.label(
            allow_single_file = True,
            doc = "Optional capability audit file.",
        ),
        "_compiler": attr.label(
            default = Label("@quoll_toolchain//:quoll"),
            allow_single_file = True,
            executable = True,
            cfg = "exec",
        ),
        "_stdlib": attr.label(
            default = Label("@quoll_toolchain//:stdlib"),
            allow_files = True,
        ),
    },
)

def _compile_binary(ctx, out, keep_ir = False):
    srcs = ctx.files.srcs
    if not srcs:
        fail("Target '{}' requires at least one source file in srcs".format(ctx.label.name))

    entry = _pick_entry(srcs, ctx.file.main)
    if entry not in srcs:
        srcs = list(srcs) + [entry]

    dep_modules = _collect_modules(ctx.attr.deps)
    manifest = _write_manifest(ctx, ctx.label.name, entry, srcs, dep_modules, use_short_path = False)
    dep_files = _dep_src_files(dep_modules)
    stdlib_files = ctx.files._stdlib
    compiler = ctx.executable._compiler
    audit_files = [ctx.file.audit] if ctx.file.audit else []

    outputs = [out]
    args = [
        compiler.path,
        "build",
        "--modules",
        manifest.path,
        "--opt-level",
        str(ctx.attr.opt_level),
    ]
    if keep_ir:
        args.append("--keep-ir")
        ir = ctx.actions.declare_file(out.basename + ".ll")
        outputs.append(ir)
    args.append(entry.path)
    if ctx.file.audit:
        args.append(ctx.file.audit.path)
    args.extend(["-o", out.path])

    cmd = "export PATH={prefix}:\"$PATH\"\nexec {run}".format(
        prefix = _shell_quote(_LLVM_PATH_PREFIX),
        run = " ".join([_shell_quote(a) for a in args]),
    )

    ctx.actions.run_shell(
        inputs = depset(srcs + dep_files + stdlib_files + [manifest] + audit_files),
        tools = [compiler],
        outputs = outputs,
        command = cmd,
        env = {
            "QUOLL_CACHE": "off",
        },
        use_default_shell_env = True,
        mnemonic = "QuollBuild",
        progress_message = "Building Quoll binary %s" % ctx.label,
    )
    return outputs

def _quoll_binary_impl(ctx):
    out = ctx.actions.declare_file(ctx.label.name)
    outputs = _compile_binary(ctx, out, keep_ir = ctx.attr.keep_ir)
    runfiles = ctx.runfiles(files = ctx.files.data)
    return [
        DefaultInfo(
            executable = out,
            files = depset(outputs),
            runfiles = runfiles,
        ),
    ]

quoll_binary = rule(
    implementation = _quoll_binary_impl,
    executable = True,
    attrs = {
        "srcs": attr.label_list(
            allow_files = [".ql"],
            mandatory = True,
            doc = "Quoll source files for the root program.",
        ),
        "main": attr.label(
            allow_single_file = [".ql"],
            doc = "Optional entrypoint .ql file (defaults to main.ql or first src).",
        ),
        "deps": attr.label_list(
            providers = [QuollModuleInfo],
            doc = "quoll_library dependencies.",
        ),
        "opt_level": attr.int(
            default = 3,
            values = [0, 1, 2, 3],
            doc = "LLVM optimization level (0..3).",
        ),
        "keep_ir": attr.bool(
            default = False,
            doc = "Also produce the emitted LLVM IR (.ll) file.",
        ),
        "audit": attr.label(
            allow_single_file = True,
            doc = "Optional capability audit file.",
        ),
        "data": attr.label_list(
            allow_files = True,
            doc = "Runtime data files.",
        ),
        "_compiler": attr.label(
            default = Label("@quoll_toolchain//:quoll"),
            allow_single_file = True,
            executable = True,
            cfg = "exec",
        ),
        "_stdlib": attr.label(
            default = Label("@quoll_toolchain//:stdlib"),
            allow_files = True,
        ),
    },
)

def _quoll_test_impl(ctx):
    runner = ctx.actions.declare_file(ctx.label.name + "_runner.sh")
    runfiles_list = list(ctx.files.data)
    expanded_args = [ctx.expand_location(a, targets = ctx.attr.data) for a in ctx.attr.program_args]
    extra_args = " ".join([_shell_quote(a) for a in expanded_args])

    if ctx.attr.mode == "native":
        bin_file = ctx.actions.declare_file(ctx.label.name + ".bin")
        _compile_binary(ctx, bin_file, keep_ir = False)
        runfiles_list.append(bin_file)
        exec_line = "./" + _shell_quote(bin_file.short_path) + (" " + extra_args if extra_args else "")
    elif ctx.attr.mode == "interp":
        srcs = ctx.files.srcs
        entry = _pick_entry(srcs, ctx.file.main)
        if entry not in srcs:
            srcs = list(srcs) + [entry]
        dep_modules = _collect_modules(ctx.attr.deps)
        manifest = _write_manifest(ctx, ctx.label.name, entry, srcs, dep_modules, use_short_path = True)
        dep_files = _dep_src_files(dep_modules)
        stdlib_files = ctx.files._stdlib
        compiler = ctx.executable._compiler
        runfiles_list.extend(srcs + dep_files + stdlib_files + [manifest, compiler])
        if ctx.file.audit:
            runfiles_list.append(ctx.file.audit)
        cmd_parts = [
            "QUOLL_CACHE=off",
            _shell_quote(compiler.short_path),
            "run",
            "--modules",
            _shell_quote(manifest.short_path),
            _shell_quote(entry.short_path),
        ]
        if ctx.file.audit:
            cmd_parts.append(_shell_quote(ctx.file.audit.short_path))
        if extra_args:
            cmd_parts.append("--")
            cmd_parts.append(extra_args)
        exec_line = " ".join(cmd_parts)
    else:
        fail("Invalid quoll_test mode: " + ctx.attr.mode)

    expected_check = ""
    if ctx.attr.has_expected_stdout:
        exp_file = ctx.actions.declare_file(ctx.label.name + ".expected_stdout")
        ctx.actions.write(output = exp_file, content = ctx.attr.expected_stdout)
        runfiles_list.append(exp_file)
        expected_check = """
if ! diff -u {exp} "$OUT"; then
  echo "FAIL: stdout mismatch" >&2
  exit 1
fi
""".format(exp = _shell_quote(exp_file.short_path))

    script = """#!/usr/bin/env bash
set -uo pipefail
OUT="$(mktemp)"
ERR="$(mktemp)"
trap 'rm -f "$OUT" "$ERR"' EXIT
{exec_line} >"$OUT" 2>"$ERR"
STATUS=$?
if [ "$STATUS" -ne {expected_exit} ]; then
  echo "FAIL: expected exit code {expected_exit}, got $STATUS" >&2
  cat "$OUT" >&2
  cat "$ERR" >&2
  exit 1
fi
{expected_check}
""".format(
        exec_line = exec_line,
        expected_exit = ctx.attr.expected_exit_code,
        expected_check = expected_check,
    )
    ctx.actions.write(output = runner, content = script, is_executable = True)
    return [
        DefaultInfo(
            executable = runner,
            runfiles = ctx.runfiles(files = runfiles_list),
        ),
    ]

_quoll_test = rule(
    implementation = _quoll_test_impl,
    test = True,
    attrs = {
        "srcs": attr.label_list(
            allow_files = [".ql"],
            mandatory = True,
        ),
        "main": attr.label(
            allow_single_file = [".ql"],
        ),
        "deps": attr.label_list(
            providers = [QuollModuleInfo],
        ),
        "program_args": attr.string_list(default = []),
        "mode": attr.string(
            default = "native",
            values = ["native", "interp"],
        ),
        "opt_level": attr.int(
            default = 0,
            values = [0, 1, 2, 3],
        ),
        "expected_exit_code": attr.int(default = 0),
        "has_expected_stdout": attr.bool(default = False),
        "expected_stdout": attr.string(default = ""),
        "audit": attr.label(allow_single_file = True),
        "data": attr.label_list(allow_files = True),
        "_compiler": attr.label(
            default = Label("@quoll_toolchain//:quoll"),
            allow_single_file = True,
            executable = True,
            cfg = "exec",
        ),
        "_stdlib": attr.label(
            default = Label("@quoll_toolchain//:stdlib"),
            allow_files = True,
        ),
    },
)

def quoll_test(
        name,
        srcs,
        main = None,
        deps = [],
        program_args = [],
        mode = "native",
        opt_level = 0,
        expected_exit_code = 0,
        expected_stdout = None,
        audit = None,
        data = [],
        **kwargs):
    """Macro wrapping _quoll_test so expected_stdout=None disables stdout matching."""
    _quoll_test(
        name = name,
        srcs = srcs,
        main = main,
        deps = deps,
        program_args = program_args,
        mode = mode,
        opt_level = opt_level,
        expected_exit_code = expected_exit_code,
        has_expected_stdout = expected_stdout != None,
        expected_stdout = expected_stdout if expected_stdout != None else "",
        audit = audit,
        data = data,
        **kwargs
    )

def _quoll_fmt_test_impl(ctx):
    compiler = ctx.executable._compiler
    srcs = ctx.files.srcs
    if not srcs:
        fail("quoll_fmt_test '{}' requires at least one .ql file".format(ctx.label.name))
    runner = ctx.actions.declare_file(ctx.label.name + "_fmt.sh")
    cmd = " ".join(
        [_shell_quote(compiler.short_path), "fmt", "--check"] +
        [_shell_quote(f.short_path) for f in srcs],
    )
    script = "#!/usr/bin/env bash\nset -euo pipefail\nexec " + cmd + "\n"
    ctx.actions.write(output = runner, content = script, is_executable = True)
    return [
        DefaultInfo(
            executable = runner,
            runfiles = ctx.runfiles(files = [compiler] + srcs),
        ),
    ]

quoll_fmt_test = rule(
    implementation = _quoll_fmt_test_impl,
    test = True,
    attrs = {
        "srcs": attr.label_list(
            allow_files = [".ql"],
            mandatory = True,
            doc = "Quoll source files checked for canonical formatting.",
        ),
        "_compiler": attr.label(
            default = Label("@quoll_toolchain//:quoll"),
            allow_single_file = True,
            executable = True,
            cfg = "exec",
        ),
    },
)

def _quoll_fmt_binary_impl(ctx):
    compiler = ctx.executable._compiler
    runner = ctx.actions.declare_file(ctx.label.name + "_fmt_all.sh")
    script = """#!/usr/bin/env bash
set -euo pipefail
COMPILER="$(pwd)"/{compiler}
cd "$BUILD_WORKSPACE_DIRECTORY"
if [ "$#" -gt 0 ]; then
  exec "$COMPILER" fmt "$@"
fi
FILES=()
while IFS= read -r -d '' f; do
  FILES+=("$f")
done < <(find . -maxdepth 3 -name '*.ql' -not -path './bazel-*' -print0 | sort -z)
if [ "${{#FILES[@]}}" -gt 0 ]; then
  exec "$COMPILER" fmt "${{FILES[@]}}"
fi
""".format(compiler = _shell_quote(compiler.short_path))
    ctx.actions.write(output = runner, content = script, is_executable = True)
    return [
        DefaultInfo(
            executable = runner,
            runfiles = ctx.runfiles(files = [compiler]),
        ),
    ]

quoll_fmt_binary = rule(
    implementation = _quoll_fmt_binary_impl,
    executable = True,
    attrs = {
        "_compiler": attr.label(
            default = Label("@quoll_toolchain//:quoll"),
            allow_single_file = True,
            executable = True,
            cfg = "exec",
        ),
    },
)
