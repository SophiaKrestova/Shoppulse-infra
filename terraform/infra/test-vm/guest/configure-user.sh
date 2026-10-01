#!/usr/bin/env bash
# Creates a second local user and sets a password.
# Run this only after verify-access.sh. SSH password login stays disabled.
set -euo pipefail

USER_NAME="${1:-shoppulseops}"

if [[ "$(id -u)" -eq 0 ]]; then
  echo "Run this as azureuser. The script calls sudo itself." >&2
  exit 1
fi

if [[ "${USER_NAME}" == "root" || "${USER_NAME}" == "azureuser" ]]; then
  echo "Refusing to modify ${USER_NAME}." >&2
  exit 1
fi

if id "${USER_NAME}" >/dev/null 2>&1; then
  echo "User ${USER_NAME} already exists. Password will be replaced."
else
  sudo useradd --create-home --shell /bin/bash "${USER_NAME}"
  echo "Created ${USER_NAME}."
fi

read -r -s -p "New password for ${USER_NAME}: " PASS
echo
read -r -s -p "Repeat password: " PASS2
echo

if [[ -z "${PASS}" || "${PASS}" != "${PASS2}" ]]; then
  echo "Passwords were empty or did not match. User was not given a new password." >&2
  exit 1
fi

printf '%s:%s\n' "${USER_NAME}" "${PASS}" | sudo chpasswd
unset PASS PASS2

echo "--- account exists ---"
sudo -u "${USER_NAME}" id

echo "Password is set. SSH still accepts keys only."
echo "In this same session, prove the password with: su - ${USER_NAME}"
