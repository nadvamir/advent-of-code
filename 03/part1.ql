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
      k = 1
      while i + k < N and j + k < N
        if map[i][j + k] == '#' and map[i + k][j] == '#' and map[i + k][j + k] == '#'
          result += 1
        k += 1
  result


main(input: Str) =
  expect(solve(aoc.sample(input)) == 91)
  aoc.run(input, solve)
