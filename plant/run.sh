#!/usr/bin/env bash
# Runs the plant-profile benchmark (SPEC.md) with released VajraDB binaries: the tags defined,
# the history loaded offline into a new data directory, the most recent windows written
# through a running server, then the server reopened, queried, and every answer checked
# against the readings regenerated from the seed. Everything is measured from outside, as a
# user could: wall time, the server's resident memory (VmRSS in /proc), the data directory's
# size (du), the documented HTTP API and its /metrics.
#
#   VAJRADB_BIN=/path/to/release plant/run.sh
#
# Settings, from the environment:
#   VAJRADB_BIN  directory holding vajradb-cli and vajradb-server (default: on PATH)
#   WORK         where the data directory goes (default: ./work; it is deleted first)
#   TAGS         tags (default 10000)
#   PROFILE      plant or one (SPEC.md, Profiles; default plant)
#   DEFINE       how the tags are defined: dir (vajradb-cli settings --dir, the default) or
#                server (vajradb-cli settings --server, through a running server)
#   HISTORY      windows of 600 s loaded offline (default 135; 83349 for twenty trillion
#                readings at 10^7 tags; 0 for none)
#   TAIL         windows written through the server after it (default 27; 64, or 1008 for a
#                week)
#   SEAL_EVERY   if set, the server's --seal-every in seconds, and the tail is written one
#                window per seal (paced): each window waits for its interval and for a seal
#                to end after it was written. TAGS=1000000 HISTORY=0 TAIL=1008 SEAL_EVERY=15
#                is a week of a million tags sealed every 10 minutes of the readings' time
#   YEAR         windows of one one-second tag (profile second) loaded offline after, for
#                /plot, /time-weighted and /stats over them (default 52560, a year; 0 for
#                none)
#   PARTS        files fed in parallel, one generator each (default: the CPU count)
#   SEED         the seed (default 1)
#   SAMPLE       tags checked over the whole history (default 1000)
#   LAST_DAY     tags checked over the last day (default: every tag)
#   RUNS         times each query is asked (default 5)
#   PORT         the server's port (default 8650)
#   LICENSE      a license file, installed in the data directory before the tags are defined:
#                from 0.10.0, more than 10,000 tags need one (README.md)
#
# What it prints goes to WORK/run.log too, beside samples.txt (each second: the time, the
# server's VmRSS in kB, and from /metrics the last seal's end, the seals' total seconds,
# their count, and the archive's data and late files, then VmRSS's anonymous and file-backed
# parts in kB) and probe.txt (each write of the probe: when it was sent, its milliseconds).
# It ends with the totals: readings written and points stored, and readings a point.
set -euo pipefail
here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
bin=${VAJRADB_BIN:+$VAJRADB_BIN/}
cli=${bin}vajradb-cli server=${bin}vajradb-server
work=${WORK:-$PWD/work}
tags=${TAGS:-10000} profile=${PROFILE:-plant} define=${DEFINE:-dir}
history=${HISTORY:-135} tail=${TAIL:-27} seal=${SEAL_EVERY:-} year=${YEAR:-52560}
parts=${PARTS:-$(nproc)} seed=${SEED:-1} sample=${SAMPLE:-1000} last_day=${LAST_DAY:-$tags}
runs=${RUNS:-5} port=${PORT:-8650} license=${LICENSE:-}
end=$((history + tail))
url=http://127.0.0.1:$port

# Built here unless there is no cargo (in a container given a built plant).
if command -v cargo > /dev/null; then cargo build --release --quiet --manifest-path "$here/Cargo.toml"; fi
plant=$here/target/release/plant
[ -z "$license" ] || license=$(realpath "$license")
rm -rf "$work" && mkdir -p "$work" && cd "$work"
exec > >(tee run.log) 2>&1
"$cli" --version
# The machine, for RESULTS.md's Machines: CPU, memory, the data directory's file system, OS.
{ lscpu | grep -E '^(Model name|CPU\(s\)|Thread|Core|Socket|L3|CPU max MHz|Hypervisor)'
  free -m | sed -n 2,3p; df -hT "$work" | tail -1; uname -r
  grep '^PRETTY_NAME' /etc/os-release; } 2> /dev/null | sed 's/^/machine: /' || true

now() { date +%s.%N; }
since() { awk -v a="$1" -v b="$(now)" 'BEGIN { printf "%.2f", b - a }'; }
# rss: the server's resident memory in kB, as the OS reports it.
rss() { awk '/^VmRSS/ { print $2 }' "/proc/$pid/status" 2> /dev/null || true; }
# VmRSS's anonymous and file-backed parts in kB: mapped files count in VmRSS but are the
# page cache, which the kernel takes back under pressure.
rss_parts() { awk '/^RssAnon/ { a = $2 } /^RssFile/ { f = $2 } END { print a + 0, f + 0 }' "/proc/$pid/status" 2> /dev/null || echo 0 0; }
mb() { awk -v k="$1" 'BEGIN { printf "%.0f MB", k * 1024 / 1e6 }'; }
# disk: the data directory's size, its archive/ and catalog.redb (docs: Data on disk), and
# bytes a reading of the readings written so far.
disk() {
  for f in data data/archive data/catalog.redb; do du -sb "$f"; done | awk -v r="$readings" '
    { b[NR] = $1 } END { printf "directory %d bytes (archive/ %d, catalog.redb %d), %.3f bytes a reading\n",
      b[1], b[2], b[3], r ? b[1] / r : 0 }'
}

# serve ARGS...: starts the server on the data directory, and waits for its listening line.
pid=
trap 'kill -TERM $pid 2> /dev/null || true' EXIT
serve() {
  start=$(now)
  "$server" --dir data --listen "127.0.0.1:$port" "$@" > server.log 2>&1 &
  pid=$!
  until grep -q listening server.log; do
    kill -0 "$pid" 2> /dev/null || { cat server.log; exit 1; }
    sleep 0.01
  done
  opened=$(since "$start")
}
# stop: stops the server as an operator would (SIGTERM: it seals and exits).
stop() { kill -TERM "$pid" && wait "$pid" || true; }
# seals: the seals the server has ended, from /metrics.
seals() { "$plant" get --server "$url" /metrics | awk '/^vajradb_seal_duration_seconds_count / { c = $2 } END { print c + 0 }'; }
# cpu: the server's CPU seconds so far, as the OS counts them.
cpu() { awk -v hz="$(getconf CLK_TCK)" '{ sub(/.*\) /, ""); print ($12 + $13) / hz }' "/proc/$pid/stat"; }

# The bound: what vajradb-cli suggest proposes from a day of tag 0's readings.
"$plant" series --seed "$seed" --tag 0 --to 144 > tag0.csv
read -r dev step < <("$cli" suggest tag0.csv | sed -n 's/.* dev \([^ ]*\) step \([^ ]*\)$/\1 \2/p' | head -1)
echo "bound: dev $dev step $step ($profile profile)"
"$plant" settings --profile "$profile" --tags "$tags" --dev "$dev" --step "$step" > settings.jsonl
# A tag of its own for the write probe below.
echo '{"tag":"probe/write","codec":"lossless","dev":0,"step":0}' >> settings.jsonl
# The license, where the server and vajradb-cli read it: the data directory's license.
if [ -n "$license" ]; then
  mkdir -p data && cp "$license" data/license
  echo "license: $("$cli" license data/license 2>&1 | grep -E '^(licensee|tags|expires|state):' | paste -sd' ' -)"
fi

if [ "$define" = server ]; then
  serve
  start=$(now)
  "$cli" settings --server "$url" settings.jsonl
  took=$(since "$start")
  stop
else
  start=$(now)
  "$cli" settings --dir data settings.jsonl
  took=$(since "$start")
fi
du -sb data/catalog.redb | awk -v t="$took" -v d="$define" \
  '{ printf "define: %.2f s (settings --%s), catalog.redb %d bytes\n", t, d, $1 }'

# feed FROM TO CHUNK M PLANT-ARGS...: M process substitutions, each a generator's output.
feed() {
  local from=$1 to=$2 chunk=$3 m=$4 k
  shift 4
  files=()
  for k in $(seq 0 $((m - 1))); do
    files+=("<(\"$plant\" readings --seed $seed --from $from --to $to --chunk $chunk --part $k/$m $*)")
  done
}
# import ARGS...: runs vajradb-cli import on the files feed made, and counts the readings.
readings=0
import() {
  out=$(eval "\"$cli\" import $* --parallel --max-ahead 0 ${files[*]}")
  readings=$((readings + ${out%% *}))
}
# load WHAT ARGS...: imports, and says how fast.
load() {
  local what=$1 start took
  shift
  start=$(now)
  import "$@"
  took=$(since "$start")
  echo "$out"
  awk -v r="${out%% *}" -v s="$took" -v w="$what" -v p="${#files[@]}" \
    'BEGIN { printf "%s: %.1f s, %.0f readings a second from %d parts\n", w, s, r / s, p }'
}

if [ "$history" -gt 0 ]; then
  feed 0 "$history" 144 "$parts" --profile "$profile" --tags "$tags"
  load "offline, $history windows" --dir data
fi

# Through the server: its memory, its seals and its archive's files (from /metrics) sampled
# every second, and a reading written to the probe tag every 0.1 s, each write's time kept.
serve --max-ahead 0 ${seal:+--seal-every "$seal"}
while kill -0 "$pid" 2> /dev/null; do
  echo "$(now) $(rss) $("$plant" get --server "$url" /metrics 2> /dev/null | awk '
    /^vajradb_last_seal_timestamp_seconds / { e = $2 } /^vajradb_seal_duration_seconds_sum / { s = $2 }
    /^vajradb_seal_duration_seconds_count / { c = $2 }
    /^vajradb_archive_files\{kind="data"\} / { d = $2 } /^vajradb_archive_files\{kind="late"\} / { l = $2 }
    END { printf "%.3f %.6f %d %d %d", e, s, c, d, l }') $(rss_parts)"
  sleep 1
done > samples.txt &
sampler=$!
"$plant" probe --server "$url" --tag probe/write --every 100 > probe.txt &
probe=$!
if [ -z "$seal" ]; then
  feed "$history" "$end" 1 "$parts" --profile "$profile" --tags "$tags"
  load "through the server, $tail windows" --server "$url"
else
  # A window per seal interval, and none before a seal has ended since the last was written,
  # so the readings never run ahead of the server's seals.
  echo "through the server, $tail windows, one each $seal s seal"
  behind=0 waited=0 longest=0 writing=0 before=$readings cpu0=$(cpu) start=$(now)
  for r in $(seq "$history" $((end - 1))); do
    feed "$r" $((r + 1)) 1 "$parts" --profile "$profile" --tags "$tags"
    t=$(now)
    import --server "$url"
    written=$(now) count=$(seals)
    writing=$(awk -v w="$writing" -v t="$t" -v n="$written" 'BEGIN { print w + n - t }')
    if awk -v t="$t" -v n="$written" -v e="$seal" 'BEGIN { exit !(n - t > e) }'; then behind=$((behind + 1)); fi
    while [ "$(seals)" -le "$count" ]; do
      kill -0 "$pid" 2> /dev/null || { echo "the server stopped:"; cat server.log; exit 1; }
      sleep 1
    done
    over=$(awk -v t="$t" -v e="$seal" -v n="$(now)" 'BEGIN { print n - t - e }')
    if awk -v o="$over" 'BEGIN { exit !(o > 0) }'; then
      waited=$((waited + 1))
      longest=$(awk -v l="$longest" -v o="$over" 'BEGIN { print (o > l ? o : l) }')
    else
      sleep "${over#-}"
    fi
    k=$((r - history + 1))
    if [ $((k % 64)) = 0 ] || [ "$k" = "$tail" ]; then
      echo "  $k windows: memory $(mb "$(rss)") (peak so far $(mb "$(awk '$2 > m { m = $2 } END { print m }' samples.txt)")), $(disk)"
    fi
  done
  awk -v r=$((readings - before)) -v w="$writing" -v n="$tail" 'BEGIN {
    printf "writing: %.2f s a window on average, %.0f readings a second\n", w / n, r / w }'
  awk -v c="$(awk -v a="$cpu0" -v b="$(cpu)" 'BEGIN { print b - a }')" -v s="$(since "$start")" \
    'BEGIN { printf "server CPU while writing: %.2f cores on average\n", c / s }'
  echo "windows whose writing took longer than the interval: $behind of $tail"
  echo "windows that waited past their interval for a seal: $waited of $tail, the longest $longest s more"
fi
# Each seal's duration: the step of the seals' total between two samples one seal apart.
awk -v e="${seal:-600}" 'FNR > 1 && $5 == c + 1 { d = $4 - s; if (d > m) m = d; o += d > e } { c = $5; s = $4 }
  END { if (c) printf "seals: %d, %.2f s on average, the longest %.2f s, %d longer than the interval\n", c, s / c, m, o
        else print "seals: none while writing" }' samples.txt
stop
wait "$sampler" "$probe" || true
awk '$2 { s += $2; n++; if ($2 > m) m = $2 } END {
  printf "memory while writing: mean %.0f MB, peak %.0f MB (VmRSS, %d samples a second apart)\n",
    s / n * 1024 / 1e6, m * 1024 / 1e6, n }' samples.txt
# Each write's time, and those sent while a seal ran: a seal's span is the end /metrics gives
# and its duration, the sum's step between two samples one seal apart.
lat() {
  sort -n | awk '{ v[NR] = $1 } END { p = int(NR * 0.99); p += p < NR * 0.99;
    if (NR) printf "%d writes, median %.1f ms, 99th percentile %.1f ms, worst %.1f ms\n", NR, v[int((NR + 1) / 2)], v[p], v[NR]
    else print "no writes" }'
}
awk 'NR == FNR { if (FNR > 1 && $5 == c + 1) { n++; a[n] = $3 - ($4 - s); b[n] = $3 } c = $5; s = $4; next }
     { while (j < n && b[j + 1] < $1) j++; print (j < n && a[j + 1] <= $1 ? "S" : "O"), $2 }' \
  samples.txt probe.txt > probe.class
echo "write latency, a reading of one tag every 0.1 s (POST /readings, or /points before it):"
echo "  all: $(awk '{ print $2 }' probe.class | lat)"
echo "  sent while a seal ran: $(awk '$1 == "S" { print $2 }' probe.class | lat)"
echo "disk: $(disk)"

serve
echo "opening: $opened s to listening, memory then $(mb "$(rss)")"
stop

if [ "$year" -gt 0 ]; then
  "$plant" settings --profile second --tags 1 --dev "$dev" --step "$step" > second.jsonl
  "$cli" settings --dir data second.jsonl
  feed 0 "$year" 144 1 --profile second --tags 1
  load "offline, $year windows of a one-second tag" --dir data
  long=second%2Fa000%2Fu00%2Ft00 le=$((year * 600000))
else
  long=plant%2Fa000%2Fu00%2Ft00 le=$((end * 600000))
fi

serve
t=plant%2Fa000%2Fu00%2Ft00 e=$((end * 600000))
# /wide: 100 tags spread over the catalog, at most 9,000 windows (a value a window each).
wide=$(awk -v n="$tags" 'BEGIN { for (j = 0; j < 100 && j < n; j++) { i = int(j * n / (n < 100 ? n : 100))
  printf "&tag=plant%%2Fa%03d%%2Fu%02d%%2Ft%02d", int(i / 10000), int(i / 100) % 100, i % 100 } }')
ws=$(((end > 9000 ? end - 9000 : 0) * 600000))
names=("/browse, the root" "/browse, a unit" "/tags?search= 1 in 10^4" "/tags?search= none"
  "/recorded" "/interpolated" "/wide, 100 tags" "/plot" "/time-weighted" "/stats")
paths=("/browse?path=plant" "/browse?path=plant%2Fa000%2Fu00" "/tags?search=u00%2Ft07"
  "/tags?search=nowhere" "/recorded?tag=$t&start=0&end=$e&limit=100000"
  "/interpolated?tag=$t&start=0&end=$e&interval=600000" "/wide?start=$ws&end=$e&interval=600000$wide"
  "/plot?tag=$long&start=0&end=$le&intervals=1000" "/time-weighted?tag=$long&start=0&end=$le"
  "/stats?tag=$long&start=0&end=$le&interval=86400000")
echo "queries, $runs each (tag 0 over its $end windows; /plot, /time-weighted and /stats over $((le / 600000)) windows of ${long//%2F//}):"
"$plant" time --server "$url" --runs "$runs" "${paths[@]}" | awk -v names="$(printf '%s\n' "${names[@]}")" '
  BEGIN { split(names, n, "\n") } { printf "  %-24s median %8.1f ms, worst %8.1f ms\n", n[NR], $2, $3 }'
echo "memory after the queries: $(mb "$(rss)")"
# Again 3 s later: a server hands freed memory back to the OS from time to time, so one
# sample right after the queries can fall before or after that.
sleep 3
echo "memory 3 s after the queries: $(mb "$(rss)")"

check() {
  local pids=() k
  for k in $(seq 0 $((parts - 1))); do
    "$plant" check --server "$url" --profile "$profile" --seed "$seed" --tags "$tags" --dev "$dev" --part "$k/$parts" "$@" > "check.$k" &
    pids+=($!)
  done
  local failed=0
  for k in "${!pids[@]}"; do wait "${pids[$k]}" || failed=1; grep -v '^checked' "check.$k" || true; done
  awk '/^checked/ { t += $2; r += $4; s += $7; o += $13 } END { printf "checked %d tags, %d readings against %d stored points: %d outside their bound\n", t, r, s, o }' check.*
  return $failed
}
echo "check: $sample tags over the whole history"
check --sample "$sample" --from 0 --to "$end"
echo "check: $last_day tags over the last day"
check --sample "$last_day" --from $((end > 144 ? end - 144 : 0)) --to "$end"

# Totals: every reading written (history, tail and the one-second tag's year), and the points
# the archive holds for them, counted with vajradb-cli inspect over each archive file (a file a
# merge removes meanwhile is skipped: its points are in the file it went into).
points=$(ls data/archive | grep -vE '\.(summary|rollup)' | sed 's|^|data/archive/|' | xargs -P "$(nproc)" -n 20 sh -c \
  'for f; do "$0" inspect "$f" 2> /dev/null | grep "points stored"; done' "$cli" |
  awk '{ for (i = 1; i < NF; i++) if ($(i + 1) == "points") s += $i } END { printf "%d", s }')
echo "totals: $readings readings written, $points points stored$(awk -v r="$readings" -v p="$points" \
  'BEGIN { if (p) printf ", %.1f readings a point", r / p }')"
