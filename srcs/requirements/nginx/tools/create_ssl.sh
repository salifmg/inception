#!/bin/sh
# Not bash because alpine dosent have it (so shell)
set -e

CERT_DIR=/etc/nginx/ssl
CRT=${CERT_DIR}/cert.crt
KEY=${CERT_DIR}/cert.key

mkdir -p "$CERT_DIR"

SUBJ="/C=FR/ST=France/L=Paris/O=42 School/OU=smagassa/CN=${DOMAIN_NAME}/"

# If key and cert already exists (volume), dosent make an other one
if [ -f "$CRT" ] && [ -f "$KEY" ]; then
  echo "[INFO] Cert exists, skipping generation."
else
  echo "[INFO] Generating self-signed certificate..."
  openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
    -keyout "$KEY" -out "$CRT" -subj "$SUBJ" >/dev/null 2>&1
  echo "[OK] Certificate created at $CERT_DIR"
fi

# If entrypoint, bc replace the current process with a new one (basically returns to the cmd line)
exec "$@"