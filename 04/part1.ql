uses fs clock

aoc = import("aoc")

parse(input: Str) = input.lines.map(_.trim)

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

solve(input: Str) = parse(input).map(count_line).sum

main(input: Str) =
  expect(count_line("rgbrgbrgbr") == 3)
  expect(count_line("?rv") == 2)
  expect(count_line("o??v???y") == 5)
  expect(count_line("??bg?v??") == 4)
  expect(count_line("??b?????") == 1)
  expect(count_line("???") == 1)
  expect(count_line("v?y") == 3)
  expect(solve(aoc.sample(input)) == 16)
  aoc.run(input, solve)
