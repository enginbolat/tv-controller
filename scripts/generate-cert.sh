#!/usr/bin/env bash
set -euo pipefail

# Generates a local RSA-2048 self-signed client certificate (PKCS#12) at
# TvController/Resources/client.p12.
#
# Note: The app automatically generates a per-device client identity in the iOS
# Keychain on first launch (`ClientIdentity.loadOrCreate()`). You only need this
# script if you want to run `ClientIdentityTests` against a bundled `client.p12`
# or test the legacy bundle-loading path.

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT_DIR="$REPO_ROOT/TvControllerTests/Fixtures"
OUT_FILE="$OUT_DIR/client.p12"
CLIENT_NAME="TvController"
PASSPHRASE="tvcontroller"

if ! command -v openssl >/dev/null 2>&1; then
  echo "Error: openssl is required but not installed." >&2
  exit 1
fi

TMP_DIR="$(mktemp -d)"
cleanup() {
  rm -rf "$TMP_DIR"
}
trap cleanup EXIT

mkdir -p "$OUT_DIR"

cat > "$TMP_DIR/cert.cnf" <<CNF
[req]
distinguished_name = dn
prompt = no

[dn]
CN = $CLIENT_NAME

[v3]
basicConstraints = CA:TRUE, pathlen:0
subjectAltName = DNS:$CLIENT_NAME
CNF

echo "Generating 2048-bit RSA key and self-signed X.509v3 certificate..."
openssl req -x509 -newkey rsa:2048 -nodes -sha256 -days 3650 -set_serial 1000 \
  -config "$TMP_DIR/cert.cnf" -extensions v3 \
  -keyout "$TMP_DIR/key.pem" -out "$TMP_DIR/cert.pem" 2>/dev/null

echo "Packaging PKCS#12 archive -> $OUT_FILE"
openssl pkcs12 -export -name "$CLIENT_NAME" \
  -inkey "$TMP_DIR/key.pem" -in "$TMP_DIR/cert.pem" \
  -out "$OUT_FILE" -passout "pass:$PASSPHRASE"

MODULUS_HEX_LEN="$(openssl x509 -in "$TMP_DIR/cert.pem" -noout -modulus | cut -d= -f2 | tr -d '\r\n' | wc -c | tr -d ' ')"
if [ "$MODULUS_HEX_LEN" -ne 512 ]; then
  echo "Warning: expected 512 hex chars (256-byte modulus), got $MODULUS_HEX_LEN" >&2
fi

echo "Done: $OUT_FILE (ignored by git)"
