#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
rc=0

while IFS= read -r f; do
  echo "=== $f ==="
  if docker run --rm -i hadolint/hadolint < "$f"; then
    echo "PASS"
  else
    echo "FAIL"
    rc=1
  fi
done < <(find "$root/repo/shoppulse" -iname 'Dockerfile*' | sort)

exit "$rc"
