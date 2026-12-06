_class_fits(s: Str, start: Int, step: Int) =
  seen = s[start]
  i = start + step
  while i < s.len_bytes
    b = s[i]
    if b != '?'
      if seen == '?': seen = b
      elif b != seen: return false
    i += step
  true

_fits(s: Str, step: Int) =
  for start in 0..step
    if not s._class_fits(start, step): return false
  true

period(s: Str) =
  for step in 1..s.len_bytes
    if s._fits(step): return step
  s.len_bytes

expect(period("rgbrgbrgbr") == 3)
expect(period("?rv") == 2)
expect(period("o??v???y") == 5)
expect(period("??bg?v??") == 4)
expect(period("??b?????") == 1)
expect(period("???") == 1)
expect(period("v?y") == 3)
expect(period("rro???g?g?????r???????g???yy?v?o???vb?g???y??v?or????r?o????????r??v?r") == 16)
