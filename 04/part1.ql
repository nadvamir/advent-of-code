uses fs clock

aoc = import("aoc")

parse(input: Str) = input.lines.map(_.trim)

solve(input: Str) = parse(input).map(period).sum

main(input: Str) =
  expect(solve(aoc.sample(input)) == 16)
  aoc.run(input, solve)
