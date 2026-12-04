uses fs clock

aoc = import("aoc")

parse(input: Str) = input.lines.map(_.trim)

has(grid, r, c) = 0 <= r < grid.len and 0 <= c < grid[r].len_bytes and grid[r][c] == '#'

squares_from(grid, r) =
  cols = (0..grid[r].len_bytes).filter(grid[r][_] == '#')
  count = 0
  for i in 0..cols.len
    c1 = cols[i]
    for j in i + 1..cols.len
      c2 = cols[j]
      bottom = r + c2 - c1
      if bottom >= grid.len: break
      if grid.has(bottom, c1) and grid.has(bottom, c2): count += 1
  count

solve(input: Str) =
  grid = parse(input)
  (0..grid.len).map(grid.squares_from(_)).sum

main(input: Str) =
  expect(solve(aoc.sample(input)) == 91)
  aoc.run(input, solve)
