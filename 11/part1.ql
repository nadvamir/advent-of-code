uses fs clock

aoc = import("aoc")

parse(input: Str) = input.lines.map(_.to_int)

solve(input: Str) = parse(input).sum

main(input: Str) =
  expect(solve(aoc.sample(input)) == 7)
  aoc.run(input, solve)
