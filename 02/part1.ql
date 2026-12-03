uses fs clock

aoc = import("aoc")

cost = (0..6).map(r => (0..6).map(c => (c - r - 1) % 6 + 1))

mapping = {
  'r': 0,
  'o': 1,
  'y': 2, 
  'g': 3,
  'b': 4,
  'v': 5
}

solve(input: Str) = 
  pattern = "roygbv"
  distance = 0
  for loc in input.trim
    distance += cost[mapping[int(pattern[distance % 6])]][mapping[int(loc)]]
  distance

main(input: Str) =
  expect(solve("roygbv") == 11)
  expect(solve("vbgyor") == 30)
  expect(solve("vvvvvv") == 35)
  aoc.run(input, solve)
