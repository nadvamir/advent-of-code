uses fs clock

aoc = import("aoc")

parse(input: Str) = input.lines.map(_.to_int)

solve(input: Str) = parse(input).fold(1, (acc, n) => acc * n)

main(input: Str) =
  expect(solve(aoc.sample(input)) == 12)
  aoc.run(input, solve)
