uses fs clock

aoc = import("aoc")

type Button = Append(digits: Str) | Mul(factor: Int) | Div(divisor: Int) | Replace(from: Str, to: Str) | Oct | Bksp

parse_button(token: Str) = matching(token)
  r"\[(?P<digits>\d+)\]": Append(digits)
  r"\[\*(?P<n>\d+)\]": Mul(n.to_int)
  r"\[/(?P<n>\d+)\]": Div(n.to_int)
  r"\[(?P<from>\d+)->(?P<to>\d+)\]": Replace(from, to)
  r"\[oct\]": Oct
  r"\[bksp\]": Bksp
  _: fail("unknown button: ${token}")

parse(input: Str) = input.words.map(parse_button)

press(button: Button, n: Int) = match button
  Append(digits): "${n}${digits}".to_int
  Mul(factor): n * factor
  Div(divisor): n // divisor
  Replace(from, to): show(n).replace(from, to).to_int
  Oct: fmt(n, "o").to_int
  Bksp: n // 10

reachable(buttons) =
  seen = set([0])
  frontier = [0]
  while true
    frontier = frontier.flat_map(n => buttons.map(_.press(n))).filter(_ < 10000).filter(_ not in seen).unique
    if frontier.len == 0: break
    seen.update(frontier)
  seen

solve(input: Str) = parse(input).reachable.items.sum

main(input: Str) =
  expect(solve(aoc.sample(input)) == 35332647)
  aoc.run(input, solve)
