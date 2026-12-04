uses fs clock

aoc = import("aoc")

parse(input: Str) = input.lines.map(_.trim)

has(grid, r, c) = 0 <= r < grid.len and 0 <= c < grid[r].len_bytes and grid[r][c] == '#'

points(grid) =
  out = []
  for r in 0..grid.len
    for c in 0..grid[r].len_bytes
      if grid[r][c] == '#': out.push((r:, c:))
  out

squares_from(grid, pts, i) =
  a = pts[i]
  count = 0
  for j in i + 1..pts.len
    b = pts[j]
    dr = b.r - a.r
    if dr > a.c: break
    dc = b.c - a.c
    if dc > 0 and grid.has(b.r + dc, b.c - dr) and grid.has(a.r + dc, a.c - dr): count += 1
  count

solve(input: Str) =
  grid = parse(input)
  pts = grid.points
  (0..pts.len).map(grid.squares_from(pts, _)).sum

main(input: Str) =
  expect(solve(aoc.sample(input)) == 196)
  aoc.run(input, solve)
