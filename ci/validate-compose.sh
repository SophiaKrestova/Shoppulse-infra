#!/usr/bin/env bash
# Перевіряє, що docker-compose.yml без синтаксичних помилок.
# Контейнери при цьому НЕ запускаються.

set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$root/repo/shoppulse"

echo "=== docker compose config ==="
docker compose config >/dev/null
echo "PASS"
