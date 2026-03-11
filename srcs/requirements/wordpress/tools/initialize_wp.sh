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

#because of option siteurl and home dosent add port if 443
#need to set the exact url (no 443, because it will just call https://smagassa.42.fr)

#could've just modify DOMAIN_NAME to https://smagassa.42.fr:port
#but would need to modify CN=${DOMAIN_NAME} TO CN=smagassa.42.fr in the nginx SSL key creation script
#and do a grep after : to compare to 443
if [ "$WP_PORT" = "443" ]; then
  WP_URL="https://${DOMAIN_NAME}"
else
  WP_URL="https://${DOMAIN_NAME}:${WP_PORT}"
fi


# test if si wp-config.php isnt already existing
# --allow-root to run as root user
# for connexion to mariadb

TARGET_DBHOST="${DB_HOST}:${DB_PORT}"

if [ -f "$CONFIG_DIR" ]; then # search for "define( *'DB_HOST'" in config file ("$CONFIG_DIR"), if found we select from DB_HOST to " space :port"
  CURRENT_DBHOST="$(grep -m1 "define( *'DB_HOST'" "$CONFIG_DIR" | sed -E "s/.*'DB_HOST',[[:space:]]*'([^']+)'.*/\1/")"

  if [ -z "$CURRENT_DBHOST" ] || [ "$CURRENT_DBHOST" != "$TARGET_DBHOST" ]; then
    rm -f "$CONFIG_DIR"
    wp --allow-root --path="${WP_PATH}" config create \
    --dbname="${DB_NAME}" \
    --dbuser="${DB_USER}" \
    --dbpass="${DB_PASSWORD}" \
    --dbhost="${TARGET_DBHOST}"
  else
    echo "[INFO] Config exists, skipping generation."
  fi
else
  wp --allow-root --path="${WP_PATH}" config create \
  --dbname="${DB_NAME}" \
  --dbuser="${DB_USER}" \
  --dbpass="${DB_PASSWORD}" \
  --dbhost="${TARGET_DBHOST}"
  rm -f /var/www/html/wp-config-sample.php
fi

# test if already created
# if not install create tables in mariadb, and admin user
if ! wp --allow-root --path="${WP_PATH}" --url="$WP_URL" core is-installed >/dev/null 2>&1; then
    wp --allow-root --path="${WP_PATH}" core install \
    --url="$WP_URL" \
    --title="Inception" \
    --admin_user="${ADMIN_USER}" \
    --admin_password="${ADMIN_PASSWORD}" \
    --admin_email="${ADMIN_EMAIL}" \
    --skip-email \
    --skip-plugins --skip-themes
fi

wp --allow-root --path="${WP_PATH}" option update home "${WP_URL}" >/dev/null
wp --allow-root --path="${WP_PATH}" option update siteurl "${WP_URL}" >/dev/null

# create user
if ! wp --allow-root --path="${WP_PATH}" user exists "${USER_EMAIL}" >/dev/null 2>&1; then
    wp --allow-root --path="${WP_PATH}" user create \
    "${CREATED_USER}" "${USER_EMAIL}" \
    --user_pass="${USER_PASSWORD}" \
    --role=author
fi

exec php-fpm8.2 -F