#!/usr/bin/env bash
# Збирає Docker-образ і дає йому ім'я.
# Приклади:
#   ./ci/build.sh api
#   ./ci/build.sh worker
#   ./ci/build.sh frontend
#   ./ci/build.sh all

set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$root"

# Тег: з Jenkins прийде TAG, інакше беремо короткий git SHA.
tag="${TAG:-$(git rev-parse --short=12 HEAD)}"
registry="${REGISTRY:-localhost:5000}"
service="${1:-all}"

build_one() {
  local name="$1"
  local dir="$2"
  local image="${registry}/${name}:${tag}"

  echo "=== build ${image} ==="

  if [[ "$name" == "frontend" ]]; then
    # Порожнє значення = фронтенд кличе API на тому ж хості (як у GitHub Actions).
    docker build --quiet --build-arg VITE_API_BASE_URL= -t "$image" "$dir"
  else
    docker build --quiet -t "$image" "$dir"
  fi

  echo "PASS ${image}"
}

case "$service" in
  api)      build_one api repo/shoppulse/api ;;
  worker)   build_one worker repo/shoppulse/worker ;;
  frontend) build_one frontend repo/shoppulse/frontend ;;
  all)
    build_one api repo/shoppulse/api
    build_one worker repo/shoppulse/worker
    build_one frontend repo/shoppulse/frontend
    ;;
  *)
    echo "Невідомий сервіс: $service"
    echo "Можна: api, worker, frontend, all"
    exit 1
    ;;
esac
