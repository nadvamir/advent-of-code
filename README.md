# Advent of Code (Quoll)

Bazel-managed repository for solving Advent of Code puzzles in [Quoll](../esolang).

## Layout

- `01/` .. `25/` — One package per day:
  - `data.in` — Puzzle input shared by both parts
  - `sample.in` — Sample input pasted verbatim from the problem statement (any `*.in` file in the folder is automatically exposed to Bazel runfiles)
  - `part1.ql` — Part 1 solution and `expect(...)` test against `sample.in`
  - `part2.ql` — Part 2 solution and `expect(...)` test against `sample.in`
  - `BUILD.bazel` — Declares `p1`, `p2`, `p1_test`, `p2_test`, and `fmt_test` via `aoc_day()`
- `aoc/` — Shared helper module:
  - `aoc.sample(input)` — reads `sample.in` beside `input` (or `aoc.sample(input, "sample2.in")` for additional sample files)
  - `aoc.run(input, solve)` — reads `data.in`, times `solve`, prints the answer to stdout, and prints elapsed microseconds to stderr
- `tools/quoll/` — Bzlmod toolchain pin (`@quoll_toolchain`) and Bazel rules (`quoll_library`, `quoll_binary`, `quoll_test`, `quoll_fmt_test`, `aoc_day`)

## Commands

Run a day's part (runs the `expect(...)` sample checks first; if they pass, solves `data.in` and prints the answer):

```sh
bazel run //01:p1
bazel run //01:p2
```

Run tests and formatting checks:

```sh
bazel test //01:all      # run p1_test, p2_test, fmt_test for day 01
bazel test //...         # run all days and shared library tests
bazel run //:fmt         # format all .ql files in place with `quoll fmt`
```

## Solving a Day

1. Paste the example input verbatim into `DD/sample.in` and your puzzle input into `DD/data.in`.
2. Update `parse`, `solve`, and the expected sample result in `DD/part1.ql`.
3. Run `bazel run //DD:p1`. If any `expect(...)` fails, it prints the mismatch and exits without printing an answer. Once all pass, it solves `DD/data.in` and prints your answer.
4. Repeat for `DD/part2.ql` and `bazel run //DD:p2`.

For multiple sample inputs, drop additional `.in` files (e.g. `DD/sample2.in`) in the day folder and check them with `expect(solve(aoc.sample(input, "sample2.in")) == ...)`. If Part 1 and Part 2 share helpers, add a sibling file (e.g. `common.ql`) and pass `aoc_day(common = ["common.ql"])` in `DD/BUILD.bazel`.

## Quoll Toolchain Pin

`MODULE.bazel` binds `@quoll_toolchain` to `../esolang/.build/toolchain` (built in `esolang` via `bash tools/toolchain.sh`), matching the convention in `forgotten-story-isometric`. Override the location at any time with:

```sh
QUOLL_TOOLCHAIN=/path/to/toolchain bazel run //01:p1
```
