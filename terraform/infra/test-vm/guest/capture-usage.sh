#!/usr/bin/env bash
# Samples CPU and memory. Prints the window and the samples. Does not interpret spikes.
set -euo pipefail

INTERVAL="${INTERVAL:-10}"
COUNT="${COUNT:-12}"

echo "capture-usage start: $(date -Is)"
echo "host: $(hostname)"
echo "command: vmstat ${INTERVAL} ${COUNT}"
echo "window: about $((INTERVAL * COUNT)) seconds, sample every ${INTERVAL}s"
echo
echo "--- memory at start ---"
free -m
echo
echo "--- vmstat (us/sy/id are CPU percent; free/buff/cache are memory in KiB) ---"
vmstat "${INTERVAL}" "${COUNT}"
echo
echo "--- memory at end ---"
free -m
echo "capture-usage end: $(date -Is)"
