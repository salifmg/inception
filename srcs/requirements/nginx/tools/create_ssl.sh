#!/bin/sh
#CAR PAS BASH SOUS ALPINE DONC SOUS SHELL
set -e

CERT_DIR=/etc/nginx/ssl
CRT=${CERT_DIR}/cert.crt
KEY=${CERT_DIR}/cert.key

mkdir -p "$CERT_DIR"

SUBJ="/C=FR/ST=France/L=Paris/O=42 School/OU=smagassa/CN=${DOMAIN_NAME}/"

# Si clef et cert existent déjà (volume monté), on n'écrase pas
if [ -f "$CRT" ] && [ -f "$KEY" ]; then
  echo "[INFO] Cert exists, skipping generation."
else
  echo "[INFO] Generating self-signed certificate..."
  openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
    -keyout "$KEY" -out "$CRT" -subj "$SUBJ" >/dev/null 2>&1
  echo "[OK] Certificate created at $CERT_DIR"
fi

#SI ENTRYPOINT CAR, REMPLACE LE PROCECUS EN COURS PAR UN NOUVEAU (ENGROS RETOURNE SUR LA CMD LINE)
exec "$@"