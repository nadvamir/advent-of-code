uses fs clock

aoc = import("aoc")

parse(input: Str) = input.lines.map(_.to_int)

solve(input: Str) =
  parse(input).tally.sort_by(e => e.1).take(3).map(_.0).reduce((a, b) => a * b)

main(input: Str) =
  expect(solve(aoc.sample(input)) == 193050)
  aoc.run(input, solve)
