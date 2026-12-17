#!/usr/bin/env bash
# Runs the plant-profile benchmark (SPEC.md) with released VajraDB binaries: the history
# loaded offline into a new data directory, the most recent windows written through a running
# server, then every answer checked against the readings regenerated from the seed.
#
#   VAJRADB_BIN=/path/to/release plant/run.sh
#
# Settings, from the environment:
#   VAJRADB_BIN  directory holding vajradb-cli and vajradb-server (default: on PATH)
#   WORK         where the data directory goes (default: ./work; it is deleted first)
#   TAGS         tags (default 10000)
#   HISTORY      windows of 600 s loaded offline (default 135; 83349 for twenty trillion
#                readings at 10^7 tags)
#   TAIL         windows written through the server after it (default 27)
#   PARTS        files fed in parallel, one generator each (default: the CPU count)
#   SEED         the seed (default 1)
#   SAMPLE       tags checked over the whole history (default 1000)
#   PORT         the server's port (default 8650)
set -euo pipefail
here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
bin=${VAJRADB_BIN:+$VAJRADB_BIN/}
cli=${bin}vajradb-cli server=${bin}vajradb-server
work=${WORK:-$PWD/work}
tags=${TAGS:-10000} history=${HISTORY:-135} tail=${TAIL:-27}
parts=${PARTS:-$(nproc)} seed=${SEED:-1} sample=${SAMPLE:-1000} port=${PORT:-8650}
end=$((history + tail))
url=http://127.0.0.1:$port

cargo build --release --quiet --manifest-path "$here/Cargo.toml"
plant=$here/target/release/plant
"$cli" --version
rm -rf "$work" && mkdir -p "$work" && cd "$work"

# The bound: what vajradb-cli suggest proposes from a day of tag 0's readings.
"$plant" series --seed "$seed" --tag 0 --to 144 > tag0.csv
read -r dev step < <("$cli" suggest tag0.csv | sed -n 's/.* dev \([^ ]*\) step \([^ ]*\)$/\1 \2/p' | head -1)
echo "bound: dev $dev step $step (one tag in five lossless)"
"$plant" settings --tags "$tags" --dev "$dev" --step "$step" > settings.jsonl
"$cli" settings --dir data settings.jsonl

# feed FROM TO CHUNK: one process substitution per part, each a generator's output.
feed() {
  files=()
  for k in $(seq 0 $((parts - 1))); do
    files+=("<(\"$plant\" readings --seed $seed --tags $tags --from $1 --to $2 --chunk $3 --part $k/$parts)")
  done
}
# load WHAT ARGS...: runs vajradb-cli import on the files feed made, and says how fast.
load() {
  local what=$1 start out took; shift
  start=$(date +%s.%N)
  out=$(eval "\"$cli\" import $* --parallel --max-ahead 0 ${files[*]}")
  took=$(echo "$(date +%s.%N) - $start" | bc)
  echo "$out"
  awk -v r="${out%% *}" -v s="$took" -v w="$what" -v p="$parts" \
    'BEGIN { printf "%s: %.1f s, %.0f readings a second from %d parts\n", w, s, r / s, p }'
}

feed 0 "$history" 144
load "offline, $history windows" --dir data

"$server" --dir data --listen "127.0.0.1:$port" --max-ahead 0 > server.log 2>&1 &
pid=$!
until grep -q listening server.log; do sleep 0.2; done
feed "$history" "$end" 1
load "through the server, $tail windows" --server "$url"
kill -TERM "$pid" && wait "$pid" || true

du -sb data/archive | awk '{ printf "archive: %d bytes\n", $1 }'
"$server" --dir data --listen "127.0.0.1:$port" > server.log 2>&1 &
pid=$!
trap 'kill -TERM $pid 2>/dev/null || true' EXIT
until grep -q listening server.log; do sleep 0.2; done
check() {
  local pids=() k
  for k in $(seq 0 $((parts - 1))); do
    "$plant" check --server "$url" --seed "$seed" --tags "$tags" --dev "$dev" --part "$k/$parts" "$@" > "check.$k" &
    pids+=($!)
  done
  local failed=0
  for k in "${!pids[@]}"; do wait "${pids[$k]}" || failed=1; grep -v '^checked' "check.$k" || true; done
  awk '/^checked/ { t += $2; r += $4; s += $7; o += $13 } END { printf "checked %d tags, %d readings against %d stored points: %d outside their bound\n", t, r, s, o }' check.*
  return $failed
}
echo "check: $sample tags over the whole history"
check --sample "$sample" --from 0 --to "$end"
echo "check: every tag over the last day"
check --from $((end - 144)) --to "$end"
