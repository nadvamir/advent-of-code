uses fs clock

aoc = import("aoc")

cost = (0..6).map(r => (0..6).map(c => (c - r - 1) % 6 + 1))

mapping = {'r': 0, 'o': 1, 'y': 2, 'g': 3, 'b': 4, 'v': 5}

solve(input: Str) =
  counts = [0] * 6
  for loc in input.trim: counts[mapping[int(loc)]] += 1
  pos = 0
  distance = 0
  for c in [0, 5, 4, 3, 2, 1]
    if counts[c] == 0: continue
    distance += cost[pos][c] + (counts[c] - 1) * 6
    pos = c
  distance

main(input: Str) =
  expect(solve("rybryb") == 32)
  expect(solve("vrvbvg") == 33)
  expect(solve("groovyyoyo") == 55)
  expect(solve("roygbvroygbvroygbv") == 103)
  aoc.run(input, solve)
