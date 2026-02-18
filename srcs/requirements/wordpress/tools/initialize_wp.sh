#!/bin/bash
set -e

WP_PATH=/var/www/html
CONFIG_DIR=/var/www/html/wp-config.php
DB_PORT=3306
DB_HOST='mariadb'


if [ -z "${DB_PASSWORD:-}" ] && [ -n "${MYSQL_PASSWORD_FILE:-}" ]; then
  [ -f "$MYSQL_PASSWORD_FILE" ] || { log_error "Missing secret file: $MYSQL_PASSWORD_FILE"; exit 1; }
  DB_PASSWORD="$(cat "${MYSQL_PASSWORD_FILE}")"
  export DB_PASSWORD
fi

if [ -z "${DB_ROOT_PASSWORD:-}" ] && [ -n "${MYSQL_ROOT_PASSWORD_FILE:-}" ]; then
  [ -f "$MYSQL_ROOT_PASSWORD_FILE" ] || { log_error "Missing secret file: $MYSQL_ROOT_PASSWORD_FILE"; exit 1; }
  DB_ROOT_PASSWORD="$(cat "${MYSQL_ROOT_PASSWORD_FILE}")"
  export DB_ROOT_PASSWORD
fi

# --- Wait until MariaDB is ready ---
echo "PING COMMENCE"

#ptetre  mysqladmin
until mariadb-admin ping -h"${DB_HOST}" -P"${DB_PORT}" -u"${DB_USER}" -p"${DB_PASSWORD}" --silent; do
  sleep 1
done

#crois mm pas besoin de host, teste et retire -h"${DB_HOST}" pr ajouter localhost
echo "PING FINI, REPONSE DE MARIADB RECUE"

# SI $MYSQL_ROOT_PASSWORD_FILE" NE FONCTIONNE 
# PAS MYSQL_ROOT_PASSWORD="$(tr -d '\r\n' < "$MYSQL_ROOT_PASSWORD_FILE")"
# ET INCORPORER SECRETS DANS LE DOCKERFILE
# OU CAT MYSQL_ROOT_PASSWORD_FILE (priorite)

#test si wp-config.php n'existe pas deja
#--allow-root pour run sous utilisateur root
# if [-f "$CONFIG_DIR"]; then
#   echo "[INFO] Config exists, skipping generation."
# else
#     wp --allow-root --path="${WP_PATH}" config create \
#     --dbname="${DB_NAME}" \
#     --dbuser="${DB_USER}" \
#     --dbpass="${MYSQL_PASSWORD_FILE}" \
#     --dbhost="${DB_PORT}"
# fi

# SI $MYSQL_PASSWORD_FILE" NE FONCTIONNE 
# PAS DB_PASSWORD="$(tr -d '\r\n' < "$MYSQL_PASSWORD_FILE")"
# ET INCORPORER SECRETS DANS LE DOCKERFILE

# OU CAT MYSQL_PASSWORD_FILE

#pr l'instant
# exec bash

exec php-fpm8.2 -F