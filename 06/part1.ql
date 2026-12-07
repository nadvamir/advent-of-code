uses fs clock

aoc = import("aoc")

link(graph, a: Int, b: Int) =
  if a not in graph: graph[a] = [b]
  elif b not in graph[a]: graph[a].push(b)

parse(input: Str) =
  graph = {}
  for line in input.lines
    lhs, rhs = line.trim.split_once("-") else continue
    u = lhs.to_int
    for part in rhs.split(",")
      v = part.to_int
      graph.link(u, v)
      graph.link(v, u)
  graph

distances(graph, start: Int) =
  dist = {start: 0}
  queue = [start]
  head = 0
  while head < queue.len
    node = queue[head]
    head += 1
    step = dist[node] + 1
    for neighbor in graph[node]
      if neighbor not in dist
        dist[neighbor] = step
        queue.push(neighbor)
  dist

solve(input: Str) =
  graph = parse(input)
  dists = graph.keys.filter(graph[_].len == 2).map(graph.distances(_))
  graph.keys.find(node => dists.all(_[node] == dists[0][node])) else fail("no center found")

main(input: Str) =
  expect(solve(aoc.sample(input)) == 6)
  aoc.run(input, solve)
