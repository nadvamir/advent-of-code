uses fs clock

aoc = import("aoc")

solve(input: Str) =
  "r v b g y o".words.fold(0, (d, c) =>
    n = input.count(c)
    if n == 0: d else d + ("roygbv".find_byte(int(c[0])) - d - 1) % 6 + 1 + (n - 1) * 6
  )

main(input: Str) =
  expect(solve("rybryb") == 32)
  expect(solve("vrvbvg") == 33)
  expect(solve("groovyyoyo") == 55)
  expect(solve("roygbvroygbvroygbv") == 103)
  aoc.run(input, solve)
