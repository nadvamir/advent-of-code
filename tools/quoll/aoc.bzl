"""Advent of Code day macro for Quoll solutions.

Each day package calls `aoc_day()` to declare:
  - `p1`: native binary for part1.ql, passed `data.in` (`bazel run //01:p1`)
  - `p2`: native binary for part2.ql, passed `data.in` (`bazel run //01:p2`)
  - `p1_test`, `p2_test`: verify compile-time `expect(...)` tests and clean run on `data.in`
  - `fmt_test`: verify canonical Quoll formatting (`quoll fmt --check`)

Optional arguments:
  - `common`: sibling .ql helper files shared by both parts (e.g. `common = ["common.ql"]`)
  - `deps`: extra `quoll_library` targets beyond `//aoc`
  - `input`: input filename (defaults to `"data.in"`)
"""

load("//tools/quoll:defs.bzl", "quoll_binary", "quoll_fmt_test", "quoll_test")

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

    quoll_test(
        name = "p1_test",
        srcs = p1_srcs,
        main = part1,
        deps = all_deps,
        data = data_files,
        program_args = ["$(location {})".format(input)],
        opt_level = 0,
        size = "small",
    )

    quoll_test(
        name = "p2_test",
        srcs = p2_srcs,
        main = part2,
        deps = all_deps,
        data = data_files,
        program_args = ["$(location {})".format(input)],
        opt_level = 0,
        size = "small",
    )

    quoll_fmt_test(
        name = "fmt_test",
        srcs = [part1, part2] + common,
        size = "small",
    )
