#!/usr/bin/env bash
# Відправляє зібрані образи в локальний registry (замінник ACR).
# Перевірка після пуша: curl http://localhost:5000/v2/_catalog

set -euo pipefail

tag="${TAG:-$(git rev-parse --short=12 HEAD)}"
registry="${REGISTRY:-localhost:5000}"

for name in api worker frontend; do
  image="${registry}/${name}:${tag}"
  echo "=== push ${image} ==="

  if ! docker image inspect "$image" >/dev/null 2>&1; then
    echo "FAIL: образу ${image} ще немає. Спочатку запусти build."
    exit 1
  fi

  docker push --quiet "$image"
  echo "PASS ${image}"
done
