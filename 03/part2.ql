uses fs clock

aoc = import("aoc")

parse(input: Str) = input.lines.map(_.trim)

solve(input: Str) = 
  map = parse(input)
  N = map.len
  result = 0
  for i in 0..N-1
    for j in 0..N-1
      if map[i][j] != '#': continue
      for k in 1..N
        for l in 0..k
          if i + l >= N or j + k < l or j + k - l >= N or i + k < l or i + k - l >= N or j < l or i + k >= N or j + k < 2*l or j + k - 2*l >= N: continue
          if map[i + l][j + k - l] == '#' and map[i + k - l][j - l] == '#' and map[i + k][j + k - 2*l] == '#'
            result += 1
  result

main(input: Str) =
  expect(solve(aoc.sample(input)) == 196)
  aoc.run(input, solve)
