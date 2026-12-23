//! The plant-profile benchmark (SPEC.md): its readings from a seed, its tags' settings, and a
//! checker that regenerates the readings and compares them with what a VajraDB server answers
//! over its HTTP API. No dependencies and integer arithmetic only, so every machine produces
//! the same readings.
//!
//! ```text
//! plant readings [--seed S] [--tags N] [--from W] [--to W] [--origin MS] [--chunk W] [--part K/M]
//! plant series   [--seed S] [--tag I] [--from W] [--to W] [--origin MS]
//! plant settings [--tags N] --dev D --step S
//! plant check    [--seed S] [--tags N] [--from W] [--to W] [--origin MS] [--sample K]
//!                [--part K/M] --dev D [--server http://HOST:PORT] [--token-file F]
//! plant get      [--server ...] PATH            (the body of GET PATH)
//! plant time     [--server ...] [--runs N] PATH...   (each GET's median and worst, in ms)
//! plant probe    [--server ...] --tag T [--every MS] (a reading of T every MS until stopped,
//!                                                each line the time sent and the answer's ms)
//! ```
//!
//! Every command takes `--profile plant|one|second` (SPEC.md, Profiles; default plant).

use std::collections::HashMap;
use std::io::{BufWriter, Read, Write};
use std::net::TcpStream;
use std::process::ExitCode;

/// A window: the readings of 600 s, in milliseconds.
const WINDOW: u64 = 600_000;
/// A tag bursts in one window in this many.
const BURST_EVERY: u64 = 27;

/// SplitMix64's finaliser: a well-mixed hash of `x`.
fn mix(x: u64) -> u64 {
    let mut z = x.wrapping_add(0x9E37_79B9_7F4A_7C15);
    z = (z ^ (z >> 30)).wrapping_mul(0xBF58_476D_1CE4_E5B9);
    z = (z ^ (z >> 27)).wrapping_mul(0x94D0_49BB_1331_11EB);
    z ^ (z >> 31)
}

/// Tag `i`'s key under `seed`.
fn key(seed: u64, i: u64) -> u64 {
    mix(mix(seed) ^ i)
}

/// The readings' profile (SPEC.md, Profiles).
#[derive(Clone, Copy, PartialEq)]
enum Profile {
    /// The plant profile: 24 readings a tag a window on average, bursts of 180.
    Plant,
    /// One reading a tag a window.
    One,
    /// A reading a tag a second, tags named `second/...`.
    Second,
}

/// Tag `i`'s name: 100 tags to a unit, 100 units to an area.
fn name(i: u64, p: Profile) -> String {
    format!(
        "{}/a{:03}/u{:02}/t{:02}",
        if p == Profile::Second {
            "second"
        } else {
            "plant"
        },
        i / 10_000,
        i / 100 % 100,
        i % 100
    )
}

/// Whether tag `i` is lossless: one in five, in the plant profile.
fn lossless(i: u64, p: Profile) -> bool {
    p == Profile::Plant && i % 5 == 4
}

/// Tag `i`'s readings in window `r`, as (time since the origin in ms, value in hundredths).
fn window(seed: u64, i: u64, r: u64, p: Profile) -> impl Iterator<Item = (u64, i64)> {
    let k = key(seed, i);
    let count = match p {
        Profile::Plant if (i + r).is_multiple_of(BURST_EVERY) => 180,
        Profile::Plant => 18,
        Profile::One => 1,
        Profile::Second => 600,
    };
    let period = WINDOW / count;
    let phase = k % period;
    (0..count).map(move |n| {
        let u = r * WINDOW + phase + n * period;
        (u, value(k, i, u))
    })
}

/// Tag `i`'s value (key `k`) at `u` ms after the origin, in hundredths: a level, a wave of
/// parabolic arcs of amplitude 5.00 and a period of 1 to 8 hours, and noise of -0.10 to 0.10.
fn value(k: u64, i: u64, u: u64) -> i64 {
    let level = 100 * (i % 100) as i64;
    let period = 3_600_000 * (1 + i % 8);
    let x = (u + k % period) % period;
    let half = period / 2;
    let y = x % half;
    let arc = (2000 * y * (half - y) / (half * half)) as i64;
    let wave = if x < half { arc } else { -arc };
    let noise = (mix(k ^ u) % 21) as i64 - 10;
    level + wave + noise
}

/// Writes hundredths `v` as a decimal with two places.
fn decimal(out: &mut impl Write, v: i64) -> std::io::Result<()> {
    let sign = if v < 0 { "-" } else { "" };
    write!(out, "{sign}{}.{:02}", v.abs() / 100, v.abs() % 100)
}

struct Args(HashMap<String, String>);

impl Args {
    /// Options as `--name value`, and the other arguments (paths) apart.
    fn parse(args: impl Iterator<Item = String>) -> Result<(Args, Vec<String>), String> {
        let (mut map, mut paths) = (HashMap::new(), vec![]);
        let mut args = args;
        while let Some(a) = args.next() {
            if !a.starts_with("--") {
                paths.push(a);
                continue;
            }
            let v = args.next().ok_or(format!("{a} needs a value"))?;
            map.insert(a, v);
        }
        Ok((Args(map), paths))
    }

    fn num<T: std::str::FromStr>(&self, name: &str, default: T) -> Result<T, String> {
        match self.0.get(name) {
            None => Ok(default),
            Some(v) => v.parse().map_err(|_| format!("{name}: not a number: {v}")),
        }
    }
}

fn main() -> ExitCode {
    let mut args = std::env::args().skip(1);
    let command = args.next().unwrap_or_default();
    let run = || -> Result<(), String> {
        let (a, paths) = Args::parse(args)?;
        let seed = a.num("--seed", 1u64)?;
        let tags = a.num("--tags", 1000u64)?;
        let (from, to) = (a.num("--from", 0u64)?, a.num("--to", 144u64)?);
        let origin = a.num("--origin", 0i64)?;
        let profile = match a.0.get("--profile").map_or("plant", |s| s) {
            "plant" => Profile::Plant,
            "one" => Profile::One,
            "second" => Profile::Second,
            p => return Err(format!("--profile: plant, one or second, not {p}")),
        };
        let (part, parts) = match a.0.get("--part") {
            None => (0, 1),
            Some(p) => p
                .split_once('/')
                .and_then(|(k, m)| Some((k.parse().ok()?, m.parse().ok()?)))
                .filter(|&(k, m): &(u64, u64)| k < m)
                .ok_or(format!("--part: K/M with K < M, not {p}"))?,
        };
        let out = std::io::stdout().lock();
        let io = |e: std::io::Error| e.to_string();
        match command.as_str() {
            "readings" => {
                let chunk = a.num("--chunk", 144u64)?.max(1);
                let w = Windows { seed, from, to, origin, profile };
                readings(out, &w, tags, chunk, part, parts).map_err(io)
            }
            "series" => {
                let i = a.num("--tag", 0u64)?;
                let mut out = BufWriter::new(out);
                for (u, v) in (from..to).flat_map(|r| window(seed, i, r, profile)) {
                    write!(out, "{},", origin + u as i64).map_err(io)?;
                    decimal(&mut out, v).map_err(io)?;
                    writeln!(out).map_err(io)?;
                }
                out.flush().map_err(io)
            }
            "settings" => {
                let dev = a.num("--dev", f64::NAN)?;
                let step = a.num("--step", f64::NAN)?;
                if dev.is_nan() || step.is_nan() {
                    return Err("settings needs --dev and --step".into());
                }
                let mut out = BufWriter::new(out);
                for i in 0..tags {
                    let n = name(i, profile);
                    let line = match lossless(i, profile) {
                        true => format!(r#"{{"tag":"{n}","codec":"lossless","dev":0,"step":0}}"#),
                        false => format!(
                            r#"{{"tag":"{n}","codec":"swinging_door","dev":{dev},"step":{step}}}"#
                        ),
                    };
                    writeln!(out, "{line}").map_err(io)?;
                }
                out.flush().map_err(io)
            }
            "check" => {
                let dev = a.num("--dev", f64::NAN)?;
                if dev.is_nan() {
                    return Err("check needs --dev, the bound the bounded tags were given".into());
                }
                let check = Check {
                    http: Http::new(&a)?,
                    seed,
                    origin,
                    profile,
                    dev,
                };
                let sample = a.num("--sample", tags)?.clamp(1, tags);
                check.run(tags, sample, from, to, part, parts)
            }
            "get" => {
                let path = paths.first().ok_or("get needs a PATH")?;
                let body = Http::new(&a)?.request("GET", path, "")?;
                print!("{body}");
                Ok(())
            }
            "time" => {
                let http = Http::new(&a)?;
                let runs = a.num("--runs", 5usize)?.max(1);
                for path in &paths {
                    let mut ms = vec![];
                    for _ in 0..runs {
                        let started = std::time::Instant::now();
                        http.request("GET", path, "")?;
                        ms.push(started.elapsed().as_secs_f64() * 1000.0);
                    }
                    ms.sort_by(f64::total_cmp);
                    println!("{path} {:.2} {:.2}", ms[(runs - 1) / 2], ms[runs - 1]);
                }
                Ok(())
            }
            "probe" => {
                let http = Http::new(&a)?;
                let tag = a.0.get("--tag").ok_or("probe needs --tag")?;
                let every = std::time::Duration::from_millis(a.num("--every", 100u64)?);
                let mut out = std::io::stdout().lock();
                // Releases before readings were written to /readings take them at /points.
                let mut path = "/readings";
                loop {
                    let started = std::time::Instant::now();
                    let now = std::time::SystemTime::now()
                        .duration_since(std::time::UNIX_EPOCH)
                        .map_err(|e| e.to_string())?;
                    let body = format!(r#"[{{"tag":"{tag}","t":{},"v":0}}]"#, now.as_millis());
                    match http.request("POST", path, &body) {
                        Ok(_) => {}
                        Err(e) if path == "/readings" && e.contains(" 404 ") => {
                            path = "/points";
                            continue;
                        }
                        // A server that stops ends the probe.
                        Err(_) => return Ok(()),
                    }
                    let ms = started.elapsed().as_secs_f64() * 1000.0;
                    writeln!(out, "{:.3} {ms:.2}", now.as_secs_f64()).map_err(io)?;
                    out.flush().map_err(io)?;
                    std::thread::sleep(every.saturating_sub(started.elapsed()));
                }
            }
            _ => Err(
                "usage: plant readings|series|settings|check|get|time|probe [options] (see SPEC.md)"
                    .into(),
            ),
        }
    };
    match run() {
        Ok(()) => ExitCode::SUCCESS,
        Err(e) if e.contains("Broken pipe") => ExitCode::SUCCESS,
        Err(e) => {
            eprintln!("plant: {e}");
            ExitCode::FAILURE
        }
    }
}

/// Which readings: the seed, windows `from..to`, the origin and the profile.
struct Windows {
    seed: u64,
    from: u64,
    to: u64,
    origin: i64,
    profile: Profile,
}

/// The readings of tags `part` mod `parts` in `w`'s windows, as CSV in `vajradb-cli
/// export`'s format: `chunk` windows at a time, and in each, tag after tag, each tag's
/// readings in time order.
fn readings(
    out: impl Write,
    w: &Windows,
    tags: u64,
    chunk: u64,
    part: u64,
    parts: u64,
) -> std::io::Result<()> {
    let mut out = BufWriter::with_capacity(1 << 20, out);
    writeln!(out, "tag,t_ms,value,quality")?;
    let (seed, origin, profile) = (w.seed, w.origin, w.profile);
    let mut start = w.from;
    while start < w.to {
        let end = (start + chunk).min(w.to);
        for i in (part..tags).step_by(parts as usize) {
            let n = name(i, profile);
            for (u, v) in (start..end).flat_map(|r| window(seed, i, r, profile)) {
                write!(out, "{n},{},", origin + u as i64)?;
                decimal(&mut out, v)?;
                out.write_all(b",0\n")?;
            }
        }
        start = end;
    }
    out.flush()
}

/// Compares regenerated readings with what a server answers.
struct Check {
    http: Http,
    seed: u64,
    origin: i64,
    profile: Profile,
    /// The bounded tags' `dev`.
    dev: f64,
}

/// A tag's result: readings checked, stored points read, readings outside the bound, and the
/// largest error.
#[derive(Default)]
struct Tally {
    readings: u64,
    stored: u64,
    outside: u64,
    worst: f64,
}

impl Check {
    /// Checks `sample` tags spread evenly over `tags` (those `part` mod `parts` of them),
    /// over windows `from..to`, and prints a line per tag with readings outside its bound and
    /// a total. An error if any reading is.
    fn run(
        &self,
        tags: u64,
        sample: u64,
        from: u64,
        to: u64,
        part: u64,
        parts: u64,
    ) -> Result<(), String> {
        let (mut all, mut bad_tags, mut checked) = (Tally::default(), 0, 0);
        let started = std::time::Instant::now();
        for s in (part..sample).step_by(parts as usize) {
            // Spread evenly, and through the five kinds of tag (one in five lossless).
            let i = s * tags / sample + (s % 5).min((tags / sample).saturating_sub(1));
            checked += 1;
            let dev = if lossless(i, self.profile) {
                0.0
            } else {
                self.dev
            };
            let t = self.tag(i, dev, from, to)?;
            if t.outside > 0 {
                bad_tags += 1;
                println!(
                    "{}: {} of {} readings outside dev {dev} (worst error {})",
                    name(i, self.profile),
                    t.outside,
                    t.readings,
                    t.worst
                );
            }
            all.readings += t.readings;
            all.stored += t.stored;
            all.outside += t.outside;
        }
        println!(
            "checked {checked} tags, {} readings against {} stored points in {:.1} s: \
             {} readings outside their bound, in {bad_tags} tags",
            all.readings,
            all.stored,
            started.elapsed().as_secs_f64(),
            all.outside
        );
        match all.outside {
            0 => Ok(()),
            n => Err(format!("{n} readings outside their bound")),
        }
    }

    /// Tag `i`'s readings in windows `from..to` against its stored points, read between them
    /// as the user guide says: linearly.
    fn tag(&self, i: u64, dev: f64, from: u64, to: u64) -> Result<Tally, String> {
        let mut readings = vec![];
        for (u, v) in (from..to).flat_map(|r| window(self.seed, i, r, self.profile)) {
            readings.push((self.origin + u as i64, v));
        }
        let mut t = Tally {
            readings: readings.len() as u64,
            ..Tally::default()
        };
        let (Some(first), Some(last)) = (readings.first(), readings.last()) else {
            return Ok(t);
        };
        // Stored points from before the first reading to after the last, widened until they
        // bracket both, so every reading lies between two of them.
        let mut pad = 86_400_000;
        let stored = loop {
            let points = self.recorded(i, first.0 - pad, last.0 + pad)?;
            let brackets = points.first().is_some_and(|p| p.0 <= first.0)
                && points.last().is_some_and(|p| p.0 >= last.0);
            if brackets || pad > (to - from) as i64 * WINDOW as i64 * 2 {
                break points;
            }
            pad *= 4;
        };
        t.stored = stored.len() as u64;
        let mut j = 0;
        for &(at, v) in &readings {
            let want = v as f64 / 100.0;
            while j + 1 < stored.len() && stored[j + 1].0 <= at {
                j += 1;
            }
            let got = match (stored.get(j), stored.get(j + 1)) {
                (Some(a), _) if a.0 == at => Some(a.1),
                (Some(a), Some(b)) if a.0 < at && at < b.0 && !lossless(i, self.profile) => {
                    Some(a.1 + (b.1 - a.1) * (at - a.0) as f64 / (b.0 - a.0) as f64)
                }
                _ => None,
            };
            let err = got.map_or(f64::INFINITY, |g| (g - want).abs());
            // A lossless tag's values come back as written; a bounded tag's within dev, with
            // room for the last bit of the interpolation's floating point.
            if err > dev + 1e-9 * want.abs().max(1.0) {
                t.outside += 1;
                t.worst = t.worst.max(err);
            }
        }
        Ok(t)
    }

    /// Tag `i`'s stored points from `start` to `end`, in pages.
    fn recorded(&self, i: u64, start: i64, end: i64) -> Result<Vec<(i64, f64)>, String> {
        let (mut points, mut at) = (vec![], Some(start));
        let tag = encode(&name(i, self.profile));
        while let Some(s) = at {
            let body = self.http.request(
                "GET",
                &format!("/recorded?tag={tag}&start={s}&end={end}&limit=100000"),
                "",
            )?;
            let list = body
                .split_once("\"points\":[")
                .ok_or(format!(
                    "unexpected answer: {}",
                    &body[..body.len().min(200)]
                ))?
                .1;
            let (list, rest) = list.split_once(']').unwrap_or((list, ""));
            for p in list.split('}').filter(|p| p.contains('"')) {
                let t = number(p, "t").ok_or(format!("a point without t: {p}"))?;
                let v = number(p, "v").ok_or(format!(
                    "{}: a point without a value at {t}",
                    name(i, self.profile)
                ))?;
                points.push((t as i64, v));
            }
            at = number(rest, "next").map(|n| n as i64);
        }
        Ok(points)
    }
}

/// A server's HTTP API, plain HTTP, with a token if one is given.
struct Http {
    host: String,
    token: Option<String>,
}

impl Http {
    fn new(a: &Args) -> Result<Http, String> {
        let server = a.0.get("--server").map_or("http://127.0.0.1:8650", |s| s);
        let host = server
            .strip_prefix("http://")
            .ok_or("--server: http:// only (put a TLS proxy in front for https)")?;
        let token = match a.0.get("--token-file") {
            None => std::env::var("VAJRADB_TOKEN").ok(),
            Some(f) => Some(std::fs::read_to_string(f).map_err(|e| format!("{f}: {e}"))?),
        };
        Ok(Http {
            host: host.trim_end_matches('/').to_string(),
            token: token.map(|t| t.trim().to_string()),
        })
    }

    /// The body of `METHOD path` (with `body` as JSON), an error unless it answers 2xx.
    fn request(&self, method: &str, path: &str, body: &str) -> Result<String, String> {
        let mut s = TcpStream::connect(&self.host).map_err(|e| format!("{}: {e}", self.host))?;
        let auth = match &self.token {
            Some(t) => format!("Authorization: Bearer {t}\r\n"),
            None => String::new(),
        };
        let host = self.host.replace("127.0.0.1", "localhost");
        write!(
            s,
            "{method} {path} HTTP/1.1\r\nHost: {host}\r\n{auth}Content-Type: application/json\r\n\
             Content-Length: {}\r\nConnection: close\r\n\r\n{body}",
            body.len()
        )
        .map_err(|e| e.to_string())?;
        let mut raw = vec![];
        s.read_to_end(&mut raw).map_err(|e| e.to_string())?;
        let text = String::from_utf8(raw).map_err(|e| e.to_string())?;
        let (head, body) = text.split_once("\r\n\r\n").ok_or("no HTTP answer")?;
        if !head.starts_with("HTTP/1.1 2") {
            return Err(format!(
                "{method} {path}: {} {body}",
                head.lines().next().unwrap_or("")
            ));
        }
        match head
            .to_ascii_lowercase()
            .contains("transfer-encoding: chunked")
        {
            true => Ok(unchunk(body)),
            false => Ok(body.to_string()),
        }
    }
}

/// A chunked HTTP body's content.
fn unchunk(mut body: &str) -> String {
    let mut out = String::new();
    while let Some((size, rest)) = body.split_once("\r\n") {
        let n = usize::from_str_radix(size.trim(), 16).unwrap_or(0);
        if n == 0 || rest.len() < n {
            break;
        }
        out.push_str(&rest[..n]);
        body = rest[n..].trim_start_matches("\r\n");
    }
    out
}

/// The number after `"key":` in `text`, if there is one (not `null`).
fn number(text: &str, key: &str) -> Option<f64> {
    let at = text.find(&format!("\"{key}\":"))? + key.len() + 3;
    let s = text[at..].trim_start();
    let end = s.find(|c: char| !(c.is_ascii_digit() || "+-.eE".contains(c)))?;
    s[..end].parse().ok()
}

/// `s` for a URL's query.
fn encode(s: &str) -> String {
    s.replace('/', "%2F")
}

#[cfg(test)]
mod tests {
    use super::*;

    /// The values SPEC.md lists, so any build that disagrees with it fails.
    #[test]
    fn the_spec_examples() {
        let first: Vec<_> = window(1, 0, 0, Profile::Plant).collect();
        assert_eq!(first.len(), 180); // tag 0 bursts in window 0
        let mut out = vec![];
        for &(u, v) in &first[..3] {
            write!(out, "{u} ").unwrap();
            decimal(&mut out, v).unwrap();
            out.push(b'\n');
        }
        assert_eq!(String::from_utf8(out).unwrap(), SPEC_EXAMPLE);
        assert_eq!(window(1, 1, 0, Profile::Plant).count(), 18);
        assert_eq!(window(1, 1, 0, Profile::One).count(), 1);
        assert_eq!(window(1, 1, 0, Profile::Second).count(), 600);
        assert_eq!(name(1_234_567, Profile::Plant), "plant/a123/u45/t67");
        let mut out = vec![];
        decimal(&mut out, -510).unwrap();
        assert_eq!(out, b"-5.10");
    }

    const SPEC_EXAMPLE: &str = "2669 -0.20\n6002 -0.25\n9335 -0.26\n";
}
