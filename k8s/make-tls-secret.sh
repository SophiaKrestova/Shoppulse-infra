#!/usr/bin/env bash
# Builds a self-signed TLS secret for the Application Gateway listener.
# The key stays in k8s/tls-local/ and is gitignored.
set -euo pipefail

FQDN="${1:?usage: make-tls-secret.sh <fqdn>}"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OUT="${ROOT}/tls-local"
NS="${NS:-shoppulse}"

mkdir -p "${OUT}"
chmod 700 "${OUT}"

openssl req -x509 -newkey rsa:2048 -sha256 -days 365 -nodes \
  -keyout "${OUT}/tls.key" \
  -out "${OUT}/tls.crt" \
  -subj "/CN=${FQDN}" \
  -addext "subjectAltName=DNS:${FQDN}"

chmod 600 "${OUT}/tls.key"

kubectl create namespace "${NS}" --dry-run=client -o yaml | kubectl apply -f -
kubectl -n "${NS}" create secret tls shoppulse-tls \
  --cert="${OUT}/tls.crt" \
  --key="${OUT}/tls.key" \
  --dry-run=client -o yaml | kubectl apply -f -

echo "Secret shoppulse-tls/${NS} is ready for ${FQDN}."
echo "Private key: ${OUT}/tls.key"
