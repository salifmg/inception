#!/bin/bash
set -e

# set variables that will be used (make the code clearer)
WP_PATH=/var/www/html
CONFIG_DIR=/var/www/html/wp-config.php
WP_TITLE='Inception'

RED='\033[0;31m'
log_error() { printf "%b\n" "${RED}[ERROR]${NC} $*" >&2; }

# --- Read secrets from file (/run/secrets/...) ---
if [ -z "${DB_PASSWORD:-}" ] && [ -n "${MYSQL_PASSWORD_FILE:-}" ]; then
  [ -f "$MYSQL_PASSWORD_FILE" ] || { log_error "Missing secret file: $MYSQL_PASSWORD_FILE"; exit 1; }
  DB_PASSWORD="$(cat "${MYSQL_PASSWORD_FILE}")"
fi

if [ -z "${DB_ROOT_PASSWORD:-}" ] && [ -n "${MYSQL_ROOT_PASSWORD_FILE:-}" ]; then
  [ -f "$MYSQL_ROOT_PASSWORD_FILE" ] || { log_error "Missing secret file: $MYSQL_ROOT_PASSWORD_FILE"; exit 1; }
  DB_ROOT_PASSWORD="$(cat "${MYSQL_ROOT_PASSWORD_FILE}")"
fi

# --- Read secrets from file (/run/secrets/...) ---
# reverse of -n (size not null), so -z if size is null
if [ ! -f "$CREDENTIALS_FILE" ] || [ -z "${CREDENTIALS_FILE:-}" ]; then
    { log_error "Missing secret file: $CREDENTIALS_FILE"; exit 1; }
fi


# works without -m1 and ^, but more precise
# ^ for the exact sentence at the start of a line
# -m1 take the first line (since we only have it once in our secret file useless)
# Shorter but works the same: cut -d= -f2-
# cut starting to =, and keep the 2nd element / then delete the chariot return and line break
if [ -z "${ADMIN_USER:-}" ]; then
  ADMIN_USER="$(grep -m1 '^ADMIN_USER=' "${CREDENTIALS_FILE}" | cut -d '=' -f 2- | tr -d '\r\n')"
fi

if [ -z "${ADMIN_PASSWORD:-}" ]; then
  ADMIN_PASSWORD="$(grep -m1 '^ADMIN_PASSWORD=' "${CREDENTIALS_FILE}" | cut -d '=' -f 2- | tr -d '\r\n')"
fi

if [ -z "${ADMIN_EMAIL:-}" ]; then
  ADMIN_EMAIL="$(grep -m1 '^ADMIN_EMAIL=' "${CREDENTIALS_FILE}" | cut -d '=' -f 2- | tr -d '\r\n')"
fi



if [ -z "${CREATED_USER:-}" ]; then
  CREATED_USER="$(grep -m1 '^CREATED_USER=' "${CREDENTIALS_FILE}" | cut -d '=' -f 2- | tr -d '\r\n')"
fi

if [ -z "${USER_PASSWORD:-}" ]; then
  USER_PASSWORD="$(grep -m1 '^USER_PASSWORD=' "${CREDENTIALS_FILE}" | cut -d '=' -f 2- | tr -d '\r\n')"
fi

if [ -z "${USER_EMAIL:-}" ]; then
  USER_EMAIL="$(grep -m1 '^USER_EMAIL=' "${CREDENTIALS_FILE}" | cut -d '=' -f 2- | tr -d '\r\n')"
fi


# --- Wait until MariaDB is ready ---
until mariadb-admin ping -h"${DB_HOST}" -P"${DB_PORT}" -u"${DB_USER}" -p"${DB_PASSWORD}" --silent; do
  sleep 1
done


# test if si wp-config.php isnt early existing
# --allow-root to run as root user
# for connexion to mariadb
if [ -f "$CONFIG_DIR" ]; then
  echo "[INFO] Config exists, skipping generation."
else
    wp --allow-root --path="${WP_PATH}" config create \
    --dbname="${DB_NAME}" \
    --dbuser="${DB_USER}" \
    --dbpass="${DB_PASSWORD}" \
    --dbhost="${DB_HOST}:${DB_PORT}"
    rm -f /var/www/html/wp-config-sample.php
fi

# test if already created
# if not install create tables in mariadb, and admin user
if ! wp --allow-root --path="${WP_PATH}" --url="https://""$DOMAIN_NAME" core is-installed >/dev/null 2>&1; then
    wp --allow-root --path="${WP_PATH}" core install \
    --url="https://""$DOMAIN_NAME" \
    --title="Inception" \
    --admin_user="${ADMIN_USER}" \
    --admin_password="${ADMIN_PASSWORD}" \
    --admin_email="${ADMIN_EMAIL}" \
    --skip-email \
    --skip-plugins --skip-themes
fi

# create user
if ! wp --allow-root --path="${WP_PATH}" user exists "${USER_EMAIL}" >/dev/null 2>&1; then
    wp --allow-root --path="${WP_PATH}" user create \
    "${CREATED_USER}" "${USER_EMAIL}" \
    --user_pass="${USER_PASSWORD}" \
    --role=author
fi

exec php-fpm8.2 -F