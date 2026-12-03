uses fs clock

aoc = import("aoc")

solve(input: Str) =
  input.trim.bytes.fold(0, (d, b) => d + ("roygbv".find_byte(int(b)) - d - 1) % 6 + 1)

main(input: Str) =
  expect(solve("roygbv") == 11)
  expect(solve("vbgyor") == 30)
  expect(solve("vvvvvv") == 35)
  aoc.run(input, solve)
