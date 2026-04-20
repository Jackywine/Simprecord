#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
CERT_DIR="$ROOT/.certs"
KEYCHAIN="$HOME/Library/Keychains/simprecord-build.keychain-db"
IDENTITY="Simprecord Local Code Signing"
PASSWORD="simprecord"

if security find-identity -v -p codesigning "$KEYCHAIN" 2>/dev/null | grep -q "$IDENTITY"; then
  echo "$IDENTITY"
  exit 0
fi

mkdir -p "$CERT_DIR"
openssl req \
  -x509 \
  -newkey rsa:2048 \
  -nodes \
  -keyout "$CERT_DIR/simprecord-codesign.key" \
  -out "$CERT_DIR/simprecord-codesign.crt" \
  -days 3650 \
  -subj "/CN=$IDENTITY/" \
  -addext "keyUsage=digitalSignature" \
  -addext "extendedKeyUsage=codeSigning"

openssl pkcs12 \
  -export \
  -inkey "$CERT_DIR/simprecord-codesign.key" \
  -in "$CERT_DIR/simprecord-codesign.crt" \
  -out "$CERT_DIR/simprecord-codesign.p12" \
  -passout "pass:$PASSWORD"

security delete-keychain "$KEYCHAIN" 2>/dev/null || true
security create-keychain -p "$PASSWORD" "$KEYCHAIN"
security unlock-keychain -p "$PASSWORD" "$KEYCHAIN"
security import "$CERT_DIR/simprecord-codesign.p12" -k "$KEYCHAIN" -P "$PASSWORD" -T /usr/bin/codesign
security set-key-partition-list -S apple-tool:,apple:,codesign: -s -k "$PASSWORD" "$KEYCHAIN"
security add-trusted-cert -d -r trustRoot -k "$KEYCHAIN" "$CERT_DIR/simprecord-codesign.crt"
security find-identity -v -p codesigning "$KEYCHAIN"
