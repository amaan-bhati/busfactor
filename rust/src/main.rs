//! bf-rank: reads "lines<TAB>author" rows (biggest first) on stdin and prints
//! the same format as busfactor's awk ranker:
//!   factor<TAB>authors<TAB>total
//!   lines<TAB>pct<TAB>cumpct<TAB>author   (one row per author)
//!
//! Usage: bf-rank <threshold 1-100>

use std::env;
use std::io::{self, BufRead, BufWriter, Write};
use std::process;

fn main() {
    let threshold: u64 = match env::args().nth(1).and_then(|t| t.parse().ok()) {
        Some(t) if (1..=100).contains(&t) => t,
        _ => {
            eprintln!("usage: bf-rank <threshold 1-100>");
            process::exit(2);
        }
    };

    let mut rows: Vec<(u64, String)> = Vec::new();
    for line in io::stdin().lock().lines() {
        let line = line.unwrap_or_default();
        if let Some((count, author)) = line.split_once('\t') {
            if let Ok(n) = count.trim().parse::<u64>() {
                rows.push((n, author.to_string()));
            }
        }
    }

    let out = io::stdout();
    let mut out = BufWriter::new(out.lock());

    let total: u64 = rows.iter().map(|(n, _)| n).sum();
    if rows.is_empty() || total == 0 {
        let _ = writeln!(out, "0\t0\t0");
        return;
    }

    let mut cum = 0u64;
    let mut factor = 0usize;
    for (i, (n, _)) in rows.iter().enumerate() {
        cum += n;
        if cum * 100 >= threshold * total {
            factor = i + 1;
            break;
        }
    }

    let _ = writeln!(out, "{}\t{}\t{}", factor, rows.len(), total);
    let mut cum = 0u64;
    for (n, author) in &rows {
        cum += n;
        let pct = *n as f64 * 100.0 / total as f64;
        let cum_pct = cum as f64 * 100.0 / total as f64;
        let _ = writeln!(out, "{}\t{:.1}\t{:.1}\t{}", n, pct, cum_pct, author);
    }
}
