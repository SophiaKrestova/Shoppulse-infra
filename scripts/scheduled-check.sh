#!/usr/bin/env bash
# Started by .github/workflows/scheduled-check.yml.
# Confirms the diagram monitoring stack and the test VM stack are in the repo.
# Does not call Azure.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
MON="${ROOT}/terraform/infra/monitoring"
VM="${ROOT}/terraform/infra/test-vm"

echo "scheduled-check start: $(date -u +%Y-%m-%dT%H:%M:%SZ)"

test -f "${MON}/monitoring.tf"
test -f "${VM}/vm.tf"
test -f "${VM}/network.tf"
test -f "${VM}/guest/verify-access.sh"

echo "monitoring stack: ${MON}"
echo "test vm stack: ${VM}"
echo "scheduled-check ok"
