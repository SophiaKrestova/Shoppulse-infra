#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
STACK="${1:?Usage: tf.sh <stack> [terraform command...]}"
shift

STACK_DIR="${ROOT}/infra/${STACK}"

if [[ ! -d "${STACK_DIR}" ]]; then
  echo "Unknown stack: ${STACK}" >&2
  exit 1
fi

VAR_FILE="${ROOT}/common.tfvars"
if [[ ! -f "${VAR_FILE}" ]]; then
  echo "Missing terraform/common.tfvars" >&2
  exit 1
fi

cd "${STACK_DIR}"

if [[ $# -eq 0 ]]; then
  set -- plan
fi

case "$1" in
  init|fmt|validate|version|providers)
    terraform "$@"
    ;;
  *)
    cmd="$1"
    shift
    terraform "$cmd" -var-file="${VAR_FILE}" "$@"
    ;;
esac
