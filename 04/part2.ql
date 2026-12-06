uses fs clock

aoc = import("aoc")

parse(input: Str) = input.lines.map(_.trim).join

solve(input: Str) = parse(input).period

main(input: Str) =
  expect(solve(aoc.sample(input)) == 29)
  aoc.run(input, solve)
