#!/usr/bin/env bash
# Шукає вразливості HIGH і CRITICAL у вже зібраних образах.
# Зараз білд НЕ падає, навіть якщо знахідки є (--exit-code 0).
# Коли захочеш зупиняти пайпу на вразливостях, заміни 0 на 1.

set -euo pipefail

tag="${TAG:-$(git rev-parse --short=12 HEAD)}"
registry="${REGISTRY:-localhost:5000}"

for name in api worker frontend; do
  image="${registry}/${name}:${tag}"
  echo "=== scan ${image} ==="

  if ! docker image inspect "$image" >/dev/null 2>&1; then
    echo "FAIL: образу ${image} ще немає. Спочатку запусти build."
    exit 1
  fi

  docker run --rm \
    -v /var/run/docker.sock:/var/run/docker.sock \
    -v trivy-cache:/root/.cache \
    aquasec/trivy image \
    --severity HIGH,CRITICAL \
    --exit-code 0 \
    "$image"

  echo "PASS ${image}"
done
