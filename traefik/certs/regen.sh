#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

if ! command -v mkcert >/dev/null 2>&1; then
  echo "mkcert is not installed. brew install mkcert nss" >&2
  exit 1
fi

if [[ ! -f domains.txt ]]; then
  echo "domains.txt not found next to this script." >&2
  exit 1
fi

# Read non-empty, non-comment lines into an array.
domains=()
while IFS= read -r line || [[ -n "$line" ]]; do
  line="${line%%#*}"
  line="${line#"${line%%[![:space:]]*}"}"
  line="${line%"${line##*[![:space:]]}"}"
  [[ -z "$line" ]] && continue
  domains+=("$line")
done < domains.txt

if [[ ${#domains[@]} -eq 0 ]]; then
  echo "domains.txt is empty." >&2
  exit 1
fi

cert_file="_wildcard.dev.localhost.pem"
key_file="_wildcard.dev.localhost-key.pem"

mkcert -cert-file "$cert_file" -key-file "$key_file" "${domains[@]}"

# Traefik watches its dynamic/*.yml files, not the .pem files they reference.
# Touching tls.yml forces Traefik to reread the cert without a restart.
dynamic_tls="../dynamic/tls.yml"
if [[ -f "$dynamic_tls" ]]; then
  touch "$dynamic_tls"
  reload_msg="✓ Touched $dynamic_tls — Traefik will hot-reload."
else
  reload_msg="⚠ $dynamic_tls not found — touch your dynamic TLS config manually to trigger Traefik reload."
fi

echo
echo "✓ Regenerated $cert_file with ${#domains[@]} SAN(s):"
printf '   - %s\n' "${domains[@]}"
echo
echo "$reload_msg"