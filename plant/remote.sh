#!/usr/bin/env bash
# Runs plant/run.sh on another machine over SSH, for runs longer than a hosted runner allows
# (a week of 10^7 tags, say). The machine is yours, rented or not by hand: this copies a
# release and this repository's committed files to it, starts the run so that it outlives
# the SSH session, and fetches the results.
#
#   plant/remote.sh start HOST RELEASE_DIR [NAME=VALUE...]   run.sh's settings, TAGS=... etc.
#                                                            (LICENSE=FILE is copied to HOST)
#   plant/remote.sh status HOST                              running or not, the last lines
#   plant/remote.sh fetch HOST DEST                          the results, into DEST
#   plant/remote.sh stop HOST                                stops the run
#
# HOST is anything ssh takes (user@host, or a name in ~/.ssh/config); RELEASE_DIR a released
# VajraDB for HOST's architecture, unpacked (the directory holding vajradb-cli and
# vajradb-server). On HOST everything goes under REMOTE_DIR (default plant-bench, in the
# home directory): the release in bin/, the repository in repo/, the run in work/ (its data
# directory too, so put REMOTE_DIR on the disk to measure), run.out and run.pid. plant is
# built on HOST if it has cargo; else this machine's build is copied, which needs the same
# architecture and glibc 2.34 or later on HOST.
#
# fetch copies work/'s run.log (what run.sh printed), samples.txt, probe.txt, probe.class,
# server.log and check.*, and run.out; never the data directory.
set -euo pipefail
usage() { sed -n 's/^#   //p' "$0" >&2; exit 2; }
[ $# -ge 2 ] || usage
cmd=$1 host=$2
shift 2
dir=${REMOTE_DIR:-plant-bench}
here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
running() { ssh "$host" "cd $dir 2> /dev/null && test -s run.pid && kill -0 \$(cat run.pid) 2> /dev/null"; }

case $cmd in
  start)
    [ $# -ge 1 ] || usage
    bin=$1
    shift
    [ -x "$bin/vajradb-server" ] && [ -x "$bin/vajradb-cli" ] || { echo "$bin: no vajradb-server and vajradb-cli" >&2; exit 1; }
    if running; then echo "$host: a run is going on; stop it first" >&2; exit 1; fi
    cargo build --release --quiet --manifest-path "$here/Cargo.toml"
    ssh "$host" "mkdir -p $dir && cd $dir && rm -rf bin repo && mkdir bin repo"
    tar -C "$bin" -c vajradb-cli vajradb-server | ssh "$host" "tar -C $dir/bin -x"
    git -C "$here/.." archive HEAD | ssh "$host" "tar -C $dir/repo -x"
    tar -C "$here/.." -c plant/target/release/plant | ssh "$host" "tar -C $dir/repo -x"
    # The data disk's speed, sequential and bypassing the page cache, before the run: kept as
    # disk.txt and fetched with the rest.
    ssh "$host" "cd $dir && { dd if=/dev/zero of=dd.test bs=1M count=4096 oflag=direct conv=fsync 2>&1 | tail -1
      dd if=dd.test of=/dev/null bs=1M iflag=direct 2>&1 | tail -1; rm -f dd.test; } > disk.txt; cat disk.txt"
    # A license, LICENSE=FILE among the settings, copied to HOST and named there instead.
    args=()
    for a in "$@"; do
      case $a in
        LICENSE=*) ssh "$host" "umask 077; cat > $dir/license" < "${a#LICENSE=}"; args+=(LICENSE=license) ;;
        *) args+=("$a") ;;
      esac
    done
    set -- ${args[@]+"${args[@]}"}
    settings=
    [ $# = 0 ] || settings=$(printf '%q ' "$@")
    # setsid: a process group of its own (its id the run's), so that stop reaches the server,
    # generators and checkers too.
    ssh "$host" "cd $dir && { VAJRADB_BIN=\$PWD/bin WORK=\$PWD/work nohup setsid env $settings \
      repo/plant/run.sh > run.out 2>&1 < /dev/null & echo \$! > run.pid; }"
    echo "started on $host; plant/remote.sh status $host"
    ;;
  status)
    if running; then echo running; else echo "not running"; fi
    ssh "$host" "tail -n 20 $dir/run.out; df -h $dir | tail -1; free -g | sed -n 2p"
    ;;
  fetch)
    [ $# = 1 ] || usage
    mkdir -p "$1"
    ssh "$host" "cd $dir && tar -c run.out disk.txt \$(cd work && ls run.log samples.txt probe.txt probe.class server.log check.* 2> /dev/null | sed 's|^|work/|')" |
      tar -C "$1" -x
    ls -l "$1" "$1/work"
    ;;
  stop)
    running || { echo "$host: not running"; exit 0; }
    ssh "$host" "kill -TERM -- -\$(cat $dir/run.pid)"
    ;;
  *) usage ;;
esac
