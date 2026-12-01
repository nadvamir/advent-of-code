"""Advent of Code day macro for Quoll solutions.

Each day package calls `aoc_day()` to declare two runnable targets:
  - `p1`: native binary for part1.ql (`bazel run //01:p1`)
  - `p2`: native binary for part2.ql (`bazel run //01:p2`)

Both targets receive `data.in` as their argument and include all `*.in` files
in the day directory (such as `sample.in`) in runfiles. Sample checks run inside
`main` before solving `data.in`.

Optional arguments:
  - `common`: sibling .ql helper files shared by both parts (e.g. `common = ["common.ql"]`)
  - `deps`: extra `quoll_library` targets beyond `//aoc`
  - `input`: input filename (defaults to `"data.in"`)
"""

load("//tools/quoll:defs.bzl", "quoll_binary")

def aoc_day(
        part1 = "part1.ql",
        part2 = "part2.ql",
        input = "data.in",
        common = [],
        deps = []):
    all_deps = ["//aoc"] + deps
    p1_srcs = [part1] + common
    p2_srcs = [part2] + common
    data_files = native.glob(["*.in"])
    if input not in data_files:
        data_files = data_files + [input]

    quoll_binary(
        name = "p1",
        srcs = p1_srcs,
        main = part1,
        deps = all_deps,
        data = data_files,
        args = ["$(location {})".format(input)],
        opt_level = 3,
    )

    quoll_binary(
        name = "p2",
        srcs = p2_srcs,
        main = part2,
        deps = all_deps,
        data = data_files,
        args = ["$(location {})".format(input)],
        opt_level = 3,
    )
