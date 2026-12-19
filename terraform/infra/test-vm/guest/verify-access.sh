св #!/usr/bin/env bash
set -euo pipefail

echo "verify-access start: $(date -Is)"
echo "host: $(hostname)"
echo "user: $(whoami)"
id

if [[ "$(whoami)" == "root" ]]; then
  echo "Expected a normal user, got root." >&2
  exit 1
fi

echo "--- sudo (no command that changes the system) ---"
sudo -n id

echo "verify-access ok"
