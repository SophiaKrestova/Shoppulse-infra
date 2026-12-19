#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

link() { ln -sfn "$2" "$1"; }

for stack in network aks monitoring dns test-vm; do
  dir="${ROOT}/infra/${stack}"
  [[ -d "${dir}" ]] || continue
  link "${dir}/_remote.base.tf" "../../shared/remote_state/base.tf"
  echo "linked ${stack}: _remote.base"
done

link "${ROOT}/infra/aks/_remote.network.tf" "../../shared/remote_state/network.shallow.tf"
link "${ROOT}/infra/aks/_remote.identity.tf" "../../shared/remote_state/identity.aks.tf"
link "${ROOT}/infra/aks/_remote.acr.tf" "../../shared/remote_state/acr.aks.tf"
echo "linked aks: network + identity + acr"

link "${ROOT}/infra/test-vm/_remote.network.tf" "../../shared/remote_state/network.shallow.tf"
echo "linked test-vm: network"

for stack in postgresql redis servicebus; do
  dir="${ROOT}/infra/dbs/${stack}"
  [[ -d "${dir}" ]] || continue
  link "${dir}/_remote.base.tf"    "../../../shared/remote_state/base.deep.tf"
  link "${dir}/_remote.network.tf" "../../../shared/remote_state/network.deep.tf"
  link "${dir}/_remote.identity.tf" "../../../shared/remote_state/identity.dbs.tf"
  echo "linked dbs/${stack}: remote_state"
done

link "${ROOT}/infra/dbs/postgresql/_remote.keyvault.tf" "../../../shared/remote_state/keyvault.dbs.tf"
link "${ROOT}/infra/dbs/redis/_remote.keyvault.tf" "../../../shared/remote_state/keyvault.dbs.tf"
link "${ROOT}/infra/dbs/servicebus/_remote.keyvault.tf" "../../../shared/remote_state/keyvault.dbs.tf"
echo "linked dbs: keyvault"

for stack in identity keyvault acr; do
  dir="${ROOT}/infra/security/${stack}"
  [[ -d "${dir}" ]] || continue
  link "${dir}/_remote.base.tf"    "../../../shared/remote_state/base.security.tf"
  link "${dir}/_remote.network.tf" "../../../shared/remote_state/network.security.tf"
  echo "linked security/${stack}: base + network"
done

link "${ROOT}/infra/security/acr/_remote.identity.tf" "../../../shared/remote_state/identity.sibling.tf"
echo "linked security/acr: identity"
