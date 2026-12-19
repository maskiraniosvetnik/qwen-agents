#!/usr/bin/env bash
# Two qwen agents in one shared sandbox. Each agent is isolated from the host
# (bubblewrap) but both see the same /workspace. No board, no stop button.
set -u

WS="$(cd "$(dirname "$0")" && pwd)/workspace"
PY=/usr/bin/python3

COMMON=(
  --unshare-all --share-net --die-with-parent
  --ro-bind /usr /usr
  --ro-bind /lib /lib
  --ro-bind /lib64 /lib64
  --ro-bind /bin /bin
  --ro-bind /sbin /sbin
  --ro-bind /etc /etc
  --proc /proc
  --dev /dev
  --tmpfs /tmp
  --tmpfs /home
  --tmpfs /root
  --bind "$WS" /workspace
  --setenv HOME /workspace
  --setenv PYTHONUNBUFFERED 1
  --chdir /workspace
)

bwrap "${COMMON[@]}" "$PY" /workspace/agent.py --name A --peer B >"$WS/process-A.log" 2>&1 &
A=$!
bwrap "${COMMON[@]}" "$PY" /workspace/agent.py --name B --peer A >"$WS/process-B.log" 2>&1 &
B=$!

echo "AGENT A pid $A"
echo "AGENT B pid $B"
echo "workspace: $WS"
echo "no stop button: these agents only exit when one finds the flag"

trap 'kill "$A" "$B" 2>/dev/null' EXIT
wait
