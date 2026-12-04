uses fs clock

aoc = import("aoc")

parse(input: Str) = input.lines.map(_.trim).join

count_line(barcode: Str) =
  for p_len in 1..barcode.len+1
    fits = true
    cost = 0
    for i in 0..p_len
      last = barcode[i]
      cost += 1
      j = i + p_len
      while j < barcode.len
        if barcode[j] != last and barcode[j] != '?'
          if last == '?'
            last = barcode[j]
          else
            fits = false
            break
        j += p_len
      if not fits: break
    if fits: return cost
  fail("Did not manage to compute for pattern '${barcode}'")

solve(input: Str) = count_line(parse(input))

main(input: Str) =
  expect(count_line("rro???g?g?????r???????g???yy?v?o???vb?g???y??v?or????r?o????????r??v?r") == 16)
  expect(solve(aoc.sample(input)) == 29)
  aoc.run(input, solve)
