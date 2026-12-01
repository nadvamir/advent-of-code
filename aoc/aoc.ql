_sibling(path: Str, name: Str) =
  at = path.find_last_byte('/')
  if at < 0: name else path.slice(0, at + 1) + name

sample(input_path, name: Str = "sample.in") = read(_sibling(input_path, name))

run(input_path, solve) =
  text = read(input_path)
  start = monotonic_now()
  answer = solve(text)
  elapsed_us = (monotonic_now() - start) // 1000
  print(answer)
  warn("Elapsed: ${elapsed_us}us\n")
