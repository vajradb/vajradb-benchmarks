#!/usr/bin/env bash
# Disk per tag for one-second tags, with released VajraDB binaries: the figures the user
# guide's sizing page plans with. TAGS one-second tags (the plant spec's profile `second`,
# SPEC.md) for DAYS days, stored to the bound `vajradb-cli suggest` proposes from a day of
# the plant profile's tag 0 and stored losslessly, each in a data directory of its own:
#   - loaded offline (vajradb-cli import --dir --parallel): the size once the import returns;
#   - written through a running server, a window of 600 s per seal (--seal-every SEAL_EVERY,
#     the window's readings sent once the seal before has ended): the size right after them.
# Every reading of the bounded directories is then checked against its bound (plant check).
# Sizes are du's: the directory, its archive/ (the readings) and catalog.redb (the tags, whose
# size grows with the tags, not the readings). Bytes a reading is archive/'s over the
# readings written, and a tag's year is that times a year of one-second readings.
#
#   VAJRADB_BIN=/path/to/release disk/run.sh
#
# Settings, from the environment:
#   VAJRADB_BIN  directory holding vajradb-cli and vajradb-server (default: on PATH)
#   WORK         where the data directories go (default: ./disk-work; deleted first)
#   TAGS         one-second tags (default 20)
#   DAYS         days of readings (default 7)
#   SEAL_EVERY   the server's --seal-every in seconds while it is written (default 1)
#   SEED         the seed (default 1)
#   PORT         the server's port (default 8650)
set -euo pipefail
here=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
bin=${VAJRADB_BIN:+$VAJRADB_BIN/}
cli=${bin}vajradb-cli server=${bin}vajradb-server
work=${WORK:-$PWD/disk-work}
tags=${TAGS:-20} days=${DAYS:-7} seal=${SEAL_EVERY:-1} seed=${SEED:-1} port=${PORT:-8650}
windows=$((days * 144)) url=http://127.0.0.1:$port

if command -v cargo > /dev/null; then cargo build --release --quiet --manifest-path "$here/plant/Cargo.toml"; fi
plant=$here/plant/target/release/plant
rm -rf "$work" && mkdir -p "$work" && cd "$work"
exec > >(tee run.log) 2>&1
"$cli" --version

"$plant" series --seed "$seed" --tag 0 --to 144 > tag0.csv
read -r dev step < <("$cli" suggest tag0.csv | sed -n 's/.* dev \([^ ]*\) step \([^ ]*\)$/\1 \2/p' | head -1)
"$plant" settings --profile second --tags "$tags" --dev "$dev" --step "$step" > bounded.jsonl
sed -E 's/"codec":"[^"]*"/"codec":"lossless"/; s/"dev":[^,}]*/"dev":0/; s/"step":[^,}]*/"step":0/' bounded.jsonl > lossless.jsonl
echo "$tags one-second tags, $days day(s), $((tags * windows * 600)) readings; bound: dev $dev step $step"

readings() { "$plant" readings --seed "$seed" --from "$1" --to "$2" --chunk "$3" --profile second --tags "$tags"; }
size() { du -sb "$1" | awk '{ print $1 }'; }
# report WHAT DIR: the directory's sizes, and archive/'s per reading and per tag.
report() {
  awk -v w="$1" -v d="$(size "$2")" -v a="$(size "$2/archive")" -v c="$(size "$2/catalog.redb")" \
    -v r=$((tags * windows * 600)) -v t="$tags" 'BEGIN {
    printf "  %s: directory %d bytes (archive/ %d, catalog.redb %d)\n", w, d, a, c
    printf "    readings: %.3f bytes a reading, %.2f MB a tag a year; catalog: %.1f KB a tag\n",
      a / r, a / r * 31536000 / 1e6, c / t / 1e3 }'
}

for kind in bounded lossless; do
  echo "$kind:"
  "$cli" settings --dir "$kind-offline" "$kind.jsonl" > /dev/null
  "$cli" import --dir "$kind-offline" --parallel --max-ahead 0 <(readings 0 "$windows" 144) > /dev/null
  report "offline, combined" "$kind-offline"

  "$cli" settings --dir "$kind-server" "$kind.jsonl" > /dev/null
  "$server" --dir "$kind-server" --listen "127.0.0.1:$port" --max-ahead 0 --seal-every "$seal" > server.log 2>&1 &
  pid=$!
  until grep -q listening server.log; do kill -0 "$pid" || { cat server.log; exit 1; }; sleep 0.01; done
  seals() { "$plant" get --server "$url" /metrics | awk '/^vajradb_seal_duration_seconds_count / { c = $2 } END { print c + 0 }'; }
  for r in $(seq 0 $((windows - 1))); do
    "$cli" import --server "$url" --parallel --max-ahead 0 <(readings "$r" $((r + 1)) 1) > /dev/null
    n=$(seals)
    until [ "$(seals)" -gt "$n" ]; do sleep 0.2; done
  done
  report "through a server, right after its seals" "$kind-server"
  awk -v a="$(size "$kind-server/archive")" -v b="$(size "$kind-offline/archive")" \
    'BEGIN { printf "  readings right after the seals / combined: %.1f times\n", a / b }'
  kill -TERM "$pid" && wait "$pid" || true
done

# Every reading of both bounded directories, served one at a time, against the bound.
for d in bounded-offline bounded-server; do
  "$server" --dir "$d" --listen "127.0.0.1:$port" > server.log 2>&1 &
  pid=$!
  until grep -q listening server.log; do kill -0 "$pid" || { cat server.log; exit 1; }; sleep 0.01; done
  echo "check $d: $("$plant" check --server "$url" --profile second --seed "$seed" --tags "$tags" --dev "$dev" --from 0 --to "$windows" | tail -1)"
  kill -TERM "$pid" && wait "$pid" || true
done
