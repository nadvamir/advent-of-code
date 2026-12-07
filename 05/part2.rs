use std::collections::HashSet;
use std::env;
use std::fs;
use std::path::Path;
use std::str::FromStr;
use std::time::Instant;

enum Button {
    Append(String),
    Mul(u64),
    Div(u64),
    Replace(String, String),
    Oct,
    Bksp,
}

impl FromStr for Button {
    type Err = String;

    fn from_str(token: &str) -> Result<Self, Self::Err> {
        let err = || format!("unknown button: {token}");
        let inner = token
            .strip_prefix('[')
            .and_then(|s| s.strip_suffix(']'))
            .ok_or_else(err)?;

        match inner {
            "oct" => Ok(Self::Oct),
            "bksp" => Ok(Self::Bksp),
            s if s.starts_with('*') => Ok(Self::Mul(s[1..].parse().map_err(|_| err())?)),
            s if s.starts_with('/') => Ok(Self::Div(s[1..].parse().map_err(|_| err())?)),
            s => match s.split_once("->") {
                Some((from, to)) => {
                    from.parse::<u64>().map_err(|_| err())?;
                    to.parse::<u64>().map_err(|_| err())?;
                    Ok(Self::Replace(from.into(), to.into()))
                }
                None => {
                    s.parse::<u64>().map_err(|_| err())?;
                    Ok(Self::Append(s.into()))
                }
            },
        }
    }
}

impl Button {
    fn press(&self, n: u64) -> u64 {
        match self {
            Self::Append(digits) => format!("{n}{digits}").parse().unwrap(),
            Self::Mul(factor) => n * factor,
            Self::Div(divisor) => n / divisor,
            Self::Replace(from, to) => n
                .to_string()
                .replace(from.as_str(), to.as_str())
                .parse()
                .unwrap(),
            Self::Oct => format!("{n:o}").parse().unwrap(),
            Self::Bksp => n / 10,
        }
    }
}

fn parse(input: &str) -> Vec<Button> {
    input
        .split_whitespace()
        .map(|token| token.parse().unwrap())
        .collect()
}

fn reachable(buttons: &[Button]) -> HashSet<u64> {
    let mut seen = HashSet::from([0]);
    let mut frontier = HashSet::from([0]);

    while !frontier.is_empty() {
        frontier = frontier
            .iter()
            .flat_map(|&n| buttons.iter().map(move |b| b.press(n)))
            .filter(|&n| n < 10_000 && !seen.contains(&n))
            .collect();
        seen.extend(&frontier);
    }

    seen
}

fn solve(input: &str) -> u64 {
    reachable(&parse(input)).into_iter().sum()
}

fn main() {
    let input_path = env::args()
        .nth(1)
        .unwrap_or_else(|| "05/data.in".to_owned());
    let sample_path = Path::new(&input_path).with_file_name("sample.in");

    let sample = fs::read_to_string(&sample_path).expect("failed to read sample.in");
    assert_eq!(solve(&sample), 35_332_647);

    let input = fs::read_to_string(&input_path).expect("failed to read input");
    let start = Instant::now();
    let answer = solve(&input);
    let elapsed_us = start.elapsed().as_micros();

    println!("{answer}");
    eprintln!("Elapsed: {elapsed_us}us");
}
