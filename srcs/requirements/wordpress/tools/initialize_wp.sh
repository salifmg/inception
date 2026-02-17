#!/bin/bash
set -e

WP_PATH=/var/www/html
CONFIG_DIR=/var/www/html/wp-config.php
DB_PORT=3306

# --- Wait until MariaDB is ready ---
until mysqladmin ping -h"${DB_HOST}" -P"${DB_PORT}" -u"${MYSQL_USER}" -p"${MYSQL_ROOT_PASSWORD_FILE}" --silent; do
  sleep 1
done
#ptetre mariadb-admin 
#crois mm pas besoin de host, teste et retire -h"${DB_HOST}" pr ajouter localhost

# SI $MYSQL_ROOT_PASSWORD_FILE" NE FONCTIONNE 
# PAS MYSQL_ROOT_PASSWORD="$(tr -d '\r\n' < "$MYSQL_ROOT_PASSWORD_FILE")"
# ET INCORPORER SECRETS DANS LE DOCKERFILE
# OU CAT MYSQL_ROOT_PASSWORD_FILE (priorite)

#test si wp-config.php n'existe pas deja
if [-f "$CONFIG_DIR"]; then
  echo "[INFO] Config exists, skipping generation."
else
    wp --path="${WP_PATH}" config create \
    --dbname="${DB_NAME}" \
    --dbuser="${DB_USER}" \
    --dbpass="${MYSQL_PASSWORD_FILE}" \
    --dbhost="${DB_PORT}"
fi
# --allow-root PTETRE

# SI $MYSQL_PASSWORD_FILE" NE FONCTIONNE 
# PAS DB_PASSWORD="$(tr -d '\r\n' < "$MYSQL_PASSWORD_FILE")"
# ET INCORPORER SECRETS DANS LE DOCKERFILE

# OU CAT MYSQL_PASSWORD_FILE

exec bash
#jpense pr l'instant