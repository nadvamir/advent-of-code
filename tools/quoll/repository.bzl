"""Bzlmod repository extension binding an external Quoll toolchain pin.

Mirrors the toolchain convention used by forgotten-story-isometric:
points at `esolang/.build/toolchain` (assembled by `esolang/tools/toolchain.sh`),
overridable via the `QUOLL_TOOLCHAIN` environment variable.
"""

def _quoll_toolchain_repo_impl(repository_ctx):
    env_override = repository_ctx.os.environ.get("QUOLL_TOOLCHAIN", "").strip()
    raw_path = env_override if env_override else repository_ctx.attr.path

    if raw_path.startswith("/"):
        toolchain_root = repository_ctx.path(raw_path)
    else:
        toolchain_root = repository_ctx.path(str(repository_ctx.workspace_root) + "/" + raw_path)

    compiler = toolchain_root.get_child("bin", "quoll")
    core_ql = toolchain_root.get_child("lib", "core.ql")
    manifest = toolchain_root.get_child("MANIFEST.json")

    if not compiler.exists:
        fail(
            "Quoll compiler not found at '{}'. ".format(compiler) +
            "Build the pinned toolchain in esolang with `bash tools/toolchain.sh`, " +
            "or set QUOLL_TOOLCHAIN.",
        )
    if not core_ql.exists:
        fail("Quoll stdlib not found at '{}'.".format(core_ql))

    # Reading MANIFEST.json registers a watch so rebuilding the toolchain refreshes Bazel.
    if manifest.exists:
        repository_ctx.read(manifest)
        repository_ctx.symlink(manifest, "MANIFEST.json")

    repository_ctx.symlink(toolchain_root.get_child("bin"), "bin")
    repository_ctx.symlink(toolchain_root.get_child("lib"), "lib")
    packages_dir = toolchain_root.get_child("packages")
    if packages_dir.exists:
        repository_ctx.symlink(packages_dir, "packages")

    repository_ctx.file(
        "BUILD.bazel",
        content = """package(default_visibility = ["//visibility:public"])

exports_files([
    "bin/quoll",
    "MANIFEST.json",
])

alias(
    name = "quoll",
    actual = "bin/quoll",
)

filegroup(
    name = "stdlib",
    srcs = glob(["lib/**/*"]),
)

filegroup(
    name = "packages",
    srcs = glob(["packages/**/*"], allow_empty = True),
)
""",
    )

_quoll_toolchain_repo = repository_rule(
    implementation = _quoll_toolchain_repo_impl,
    local = True,
    environ = ["QUOLL_TOOLCHAIN"],
    attrs = {
        "path": attr.string(
            mandatory = True,
            doc = "Path to the pinned Quoll toolchain directory (absolute or workspace-relative).",
        ),
    },
)

_local_tag = tag_class(
    attrs = {
        "path": attr.string(
            default = "../esolang/.build/toolchain",
            doc = "Default path to the pinned Quoll toolchain directory.",
        ),
    },
)

def _quoll_toolchain_ext_impl(module_ctx):
    toolchain_path = "../esolang/.build/toolchain"
    for mod in module_ctx.modules:
        for tag in mod.tags.local:
            toolchain_path = tag.path
    _quoll_toolchain_repo(
        name = "quoll_toolchain",
        path = toolchain_path,
    )

quoll_toolchain = module_extension(
    implementation = _quoll_toolchain_ext_impl,
    tag_classes = {
        "local": _local_tag,
    },
)
