# Advent of Code (Quoll)

Bazel-managed repository for solving Advent of Code puzzles in [Quoll](../esolang).

## Layout

- `01/` .. `25/` — One package per day:
  - `data.in` — Puzzle input shared by both parts
  - `sample.in` — Sample input pasted verbatim from the problem statement (any `*.in` file in the folder is automatically included in Bazel runfiles)
  - `part1.ql` — Part 1 solution (runs sample `expect(...)` checks before solving `data.in`)
  - `part2.ql` — Part 2 solution (runs sample `expect(...)` checks before solving `data.in`)
  - `BUILD.bazel` — Declares `p1` and `p2` via `aoc_day()`
- `aoc/` — Shared helper module:
  - `aoc.sample(input)` — reads `sample.in` beside `input` (or `aoc.sample(input, "sample2.in")` for additional sample files)
  - `aoc.run(input, solve)` — reads `data.in`, times `solve`, prints the answer to stdout, and prints elapsed microseconds to stderr
- `tools/quoll/` — Bzlmod toolchain pin (`@quoll_toolchain`) and Bazel rules (`quoll_library`, `quoll_binary`, `aoc_day`)

## Commands

Run a day's part (runs the `expect(...)` sample checks in `main`; if they pass, solves `data.in` and prints the answer):

```sh
bazel run //01:p1
bazel run //01:p2
```

Other useful commands:

```sh
bazel build //...        # compile all days and shared library
bazel run //:fmt         # format all .ql files in place with `quoll fmt`
```

## Solving a Day

1. Paste the example input verbatim into `DD/sample.in` and your puzzle input into `DD/data.in`.
2. Update `parse`, `solve`, and the `expect(...)` check in `DD/part1.ql`.
3. Run `bazel run //DD:p1`. If any `expect(...)` fails, it prints the mismatch and exits without printing an answer. Once all pass, it solves `DD/data.in` and prints your answer.
4. Repeat for `DD/part2.ql` and `bazel run //DD:p2`.

For multiple sample inputs, drop additional `.in` files (e.g. `DD/sample2.in`) in the day folder and check them with `expect(solve(aoc.sample(input, "sample2.in")) == ...)`. If Part 1 and Part 2 share helpers, add a sibling file (e.g. `common.ql`) and pass `aoc_day(common = ["common.ql"])` in `DD/BUILD.bazel`.

## Quoll Toolchain Pin

`MODULE.bazel` binds `@quoll_toolchain` to `../esolang/.build/toolchain` (built in `esolang` via `bash tools/toolchain.sh`), matching the convention in `forgotten-story-isometric`. Override the location at any time with:

```sh
QUOLL_TOOLCHAIN=/path/to/toolchain bazel run //01:p1
```
