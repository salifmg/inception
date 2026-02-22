#!/bin/bash
set -e

WP_PATH=/var/www/html
CONFIG_DIR=/var/www/html/wp-config.php
DB_PORT=3306
DB_HOST='mariadb'
WP_TITLE='Inception'

if [ -z "${DB_PASSWORD:-}" ] && [ -n "${MYSQL_PASSWORD_FILE:-}" ]; then
  [ -f "$MYSQL_PASSWORD_FILE" ] || { log_error "Missing secret file: $MYSQL_PASSWORD_FILE"; exit 1; }
  DB_PASSWORD="$(cat "${MYSQL_PASSWORD_FILE}")"
fi

if [ -z "${DB_ROOT_PASSWORD:-}" ] && [ -n "${MYSQL_ROOT_PASSWORD_FILE:-}" ]; then
  [ -f "$MYSQL_ROOT_PASSWORD_FILE" ] || { log_error "Missing secret file: $MYSQL_ROOT_PASSWORD_FILE"; exit 1; }
  DB_ROOT_PASSWORD="$(cat "${MYSQL_ROOT_PASSWORD_FILE}")"
fi

#inverse de -n (taille non nulle), donc si taille est nulle
if [ -f "$CREDENTIALS_FILE" ] || [ -z "${CREDENTIALS_FILE:-}" ]; then
    { log_error "Missing secret file: $CREDENTIALS_FILE"; exit 1; }
fi


#FONCTIONNE SANS -m1 et ^, mais plus precis
#cut -d= -f2- plus short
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


echo "PING COMMENCE"

# --- Wait until MariaDB is ready ---
until mariadb-admin ping -h"${DB_HOST}" -P"${DB_PORT}" -u"${DB_USER}" -p"${DB_PASSWORD}" --silent; do
  sleep 1
done

echo "PING FINI, REPONSE DE MARIADB RECUE"

#test si wp-config.php n'existe pas deja
# --allow-root pour run sous utilisateur root
# pr connexion a mariadb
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

admin_created="$(wp --allow-root --path="${WP_PATH}" --url="smagassa.42.fr" core is-installed)"
#si deja cree, sinon
if [ ! "$admin_created" ]; then
    wp --allow-root --path="${WP_PATH}" core install \
    --url="smagassa.42.fr" \
    --title="Inception" \
    --admin_user="${ADMIN_USER}" \
    --admin_password="${ADMIN_PASSWORD}" \
    --admin_email="${ADMIN_EMAIL}" \
    --skip-email \
    --skip-plugins --skip-themes
    #askip plus rapide avec a tester
fi

#create user
#oubien faire le wp avant, et tester val avec $?
if ! wp --allow-root --path="${WP_PATH}" user exists "${USER_EMAIL}" >/dev/null 2>&1; then
    wp --allow-root --path="${WP_PATH}" user create \
        "${CREATED_USER}" "${USER_EMAIL}" \
        --user_pass="${USER_PASSWORD}" \
        --skip-email \
        --role=author
fi

#pr l'instant
# exec bash
exec php-fpm8.2 -F