#!/usr/bin/env bash
# Asks local models six questions about a made-up plant in a released VajraDB, through goose and
# opencode, as README.md describes: a new data directory served over HTTPS with a certificate
# made here, the plant loaded with an admin token (plant.py), and each question asked with a
# read token (ask.py). The answers, beside the right ones and a first score (score.py), go to
# WORK/answers.md, without the tags' settings that models repeat (redact.py).
#
#   VAJRADB_BIN=/path/to/release models/run.sh
#
# Ollama must be running, with the models already pulled. Settings, from the environment:
#   VAJRADB_BIN  directory holding vajradb-cli and vajradb-server (default: on PATH)
#   WORK         where the data directory and the answers go (default: ./models-work; it is
#                deleted first)
#   MODELS       Ollama's names of the models, asked one after another (default qwen3.5:4b)
#   CLIENTS      goose, opencode or both (default "goose opencode")
#   QUESTIONS    which of the six (default "1 2 3 4 5 6")
#   GOOSE, OPENCODE, OLLAMA  the programs (default: on PATH)
#   OLLAMA_URL   where Ollama listens (default http://127.0.0.1:11434)
#   CTX          the context, num_ctx (default: config/Modelfile's 16384)
#   THREADS      the CPU threads, num_thread (default: config/Modelfile's 16)
#   DAY          date (the default) names the day of the failure in questions 3, 4 and 6;
#                yesterday says "yesterday" instead
#   TITLE        0 lets opencode ask the model for each session's title, which counts in the
#                time (default 1: a title is given)
#   LIMIT        seconds a question may take (default 600)
set -euo pipefail
here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
bin=${VAJRADB_BIN:+$(realpath "$VAJRADB_BIN")/}
cli=${bin}vajradb-cli server=${bin}vajradb-server
work=${WORK:-$PWD/models-work}
models=${MODELS:-qwen3.5:4b} clients=${CLIENTS:-goose opencode} questions=${QUESTIONS:-1 2 3 4 5 6}
ollama=$(command -v "${OLLAMA:-ollama}") || { echo "no ollama: set OLLAMA" >&2; exit 1; }
for c in $clients; do
  case $c in
    goose) GOOSE=$(realpath "$(command -v "${GOOSE:-goose}")") || { echo "no goose: set GOOSE" >&2; exit 1; } ;;
    opencode) OPENCODE=$(realpath "$(command -v "${OPENCODE:-opencode}")") || { echo "no opencode: set OPENCODE" >&2; exit 1; } ;;
    *) echo "unknown client $c" >&2; exit 1 ;;
  esac
done
export GOOSE OPENCODE
export OLLAMA_URL=${OLLAMA_URL:-http://127.0.0.1:11434} VAJRADB_URL=https://localhost:18650
export DAY=${DAY:-date} TITLE=${TITLE:-1} LIMIT=${LIMIT:-600}
export OLLAMA_HOST=$OLLAMA_URL PYTHONDONTWRITEBYTECODE=1
for m in $models; do "$ollama" show "$m" > /dev/null || { echo "pull it first: ollama pull $m" >&2; exit 1; }; done

rm -rf "$work" && mkdir -p "$work" && cd "$work" && work=$PWD
# The clients keep their settings, sessions and logs here, not in your home directory.
export HOME=$work/home XDG_CONFIG_HOME=$work/home/.config XDG_DATA_HOME=$work/home/.local/share
export XDG_STATE_HOME=$work/home/.local/state XDG_CACHE_HOME=$work/home/.cache
export GOOSE_DISABLE_KEYRING=1 OPENCODE_DISABLE_AUTOUPDATE=1
mkdir -p "$XDG_CONFIG_HOME/goose"
cp "$here/config/goose.yaml" "$XDG_CONFIG_HOME/goose/config.yaml"
cp "$here/config/opencode.jsonc" "$here/config/AGENTS.md" .

# A CA, and a certificate for localhost signed by it.
openssl req -x509 -newkey rsa:2048 -nodes -keyout ca.key -out ca.pem -days 30 -subj "/CN=Test CA" \
  -addext keyUsage=critical,keyCertSign,cRLSign 2> openssl.log
openssl req -newkey rsa:2048 -nodes -keyout srv.key -out srv.csr -subj "/CN=localhost" 2>> openssl.log
printf 'subjectAltName=DNS:localhost,IP:127.0.0.1\nauthorityKeyIdentifier=keyid\nsubjectKeyIdentifier=hash\n' > ext
openssl x509 -req -in srv.csr -CA ca.pem -CAkey ca.key -out srv.pem -days 30 -extfile ext 2>> openssl.log
"$cli" token --role read --name model read.token >> tokens
"$cli" token --role admin --name plant admin.token >> tokens
export SSL_CERT_FILE=$work/ca.pem NODE_EXTRA_CA_CERTS=$work/ca.pem
export VAJRADB_TOKEN; VAJRADB_TOKEN=$(cat read.token)

pids=()
stop() {
  [ -z "${OPENCODE:-}" ] || "$OPENCODE" service stop > /dev/null 2>&1 || true
  [ ${#pids[@]} -eq 0 ] || kill "${pids[@]}" 2> /dev/null || true
  wait
}
trap stop EXIT
# up LOG PID TEST...: waits until TEST succeeds, or stops with LOG if PID ends first.
up() {
  local log=$1 pid=$2; shift 2
  until "$@"; do kill -0 "$pid" 2> /dev/null || { cat "$log" >&2; exit 1; }; sleep 0.2; done
}
"$server" --dir data --listen 127.0.0.1:18650 --tokens tokens --tls-cert srv.pem --tls-key srv.key > server.log 2>&1 &
pids+=($!); up server.log $! grep -q listening server.log
python3 "$here/plant.py" "$VAJRADB_URL" admin.token plant.json > plant.log 2>&1 &
pids+=($!); up plant.log $! test -s plant.json

{ echo "# Answers, $(date -u +%F)"; echo
  "$server" --version
  "$ollama" --version 2> /dev/null | sed 's/^/ollama: /'
  for c in $clients; do echo "$c: $(if [ "$c" = goose ]; then "$GOOSE" --version; else "$OPENCODE" --version; fi)"; done
  lscpu | sed -n 's/^Model name: */CPU: /p;s/^CPU(s): */cores: /p;s/^Thread(s) per core: */threads per core: /p;s/^Hypervisor vendor: */hypervisor: /p'
  echo "vector: $(grep -m1 -owE 'avx2|avx512f|sve|asimd' /proc/cpuinfo | sort -u | tr '\n' ' ')"
  free -g | awk '/^Mem/ { print "memory: " $2 " GB" }'
  echo "GPU: $(nvidia-smi --query-gpu=name,memory.total --format=csv,noheader 2> /dev/null || echo none found)"
  df -h --output=fstype,size . | awk 'NR == 2 { print "disk: " $1 ", " $2 }'
  echo "OS: $(. /etc/os-release && echo "$PRETTY_NAME"), kernel $(uname -r)"; echo; } | sed '/./s/$/  /' | tee answers.md
for m in $models; do
  name=plant-$(echo "$m" | tr -c 'a-zA-Z0-9.\n' '-')
  sed -e "s|^FROM .*|FROM $m|" ${CTX:+-e "s|num_ctx .*|num_ctx $CTX|"} ${THREADS:+-e "s|num_thread .*|num_thread $THREADS|"} \
    "$here/config/Modelfile" > Modelfile
  "$ollama" create "$name" -f Modelfile > create.log 2>&1 || { cat create.log >&2; exit 1; }
  # shellcheck disable=SC2086  # a list
  for c in $clients; do python3 "$here/ask.py" "$c" "$m" "$name" $questions; done
done
echo "answers: $work/answers.md"
