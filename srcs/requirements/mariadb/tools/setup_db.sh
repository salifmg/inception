#!/bin/bash
set -e    # stops if theres an error

# DEBUG HANDLING
NC='\033[0m'
BLUE='\033[0;34m'
GREEN='\033[0;32m'
RED='\033[0;31m'

log_info()  { printf "%b\n" "${BLUE}[INFO]${NC} $*"; }
log_ok()    { printf "%b\n" "${GREEN}[OK]${NC} $*"; }
log_error() { printf "%b\n" "${RED}[ERROR]${NC} $*" >&2; }


# --- Read secrets from file (/run/secrets/...) ---
# check if MYSQL_PASSWORD dosent exist(unset), and MYSQL_PASSWORD_FILE does (is set)
# reads its content, return error if it cant
# assigns the content to DB_PASSWORD, and exports it
# No need to export since we give the var a value
if [ -z "${DB_PASSWORD:-}" ] && [ -n "${MYSQL_PASSWORD_FILE:-}" ]; then
  [ -f "$MYSQL_PASSWORD_FILE" ] || { log_error "Missing secret file: $MYSQL_PASSWORD_FILE"; exit 1; }
  DB_PASSWORD="$(tr -d '\r\n' < "$MYSQL_PASSWORD_FILE")"
fi

if [ -z "${DB_ROOT_PASSWORD:-}" ] && [ -n "${MYSQL_ROOT_PASSWORD_FILE:-}" ]; then
  [ -f "$MYSQL_ROOT_PASSWORD_FILE" ] || { log_error "Missing secret file: $MYSQL_ROOT_PASSWORD_FILE"; exit 1; }
  DB_ROOT_PASSWORD="$(tr -d '\r\n' < "$MYSQL_ROOT_PASSWORD_FILE")"
fi


#test local variables (env)
: "${DB_NAME:?missing DB_NAME}"
: "${DB_USER:?missing DB_USER}"
: "${DB_PASSWORD:?missing DB_PASSWORD}"
: "${DB_ROOT_PASSWORD:?missing DB_ROOT_PASSWORD}"


# -d to check if folder created / for files -f
if [ -d "/var/lib/mysql/${DB_NAME}" ]; then
  log_info "Won't start mariadb twice (dir /var/lib/mysql/${DB_NAME} exists)"
else
  service mariadb start     # start as root
fi


mkdir -p /run/mysqld /var/lib/mysql

# Makes mysql the owner of theres folders
chown -R mysql:mysql /run/mysqld /var/lib/mysql


flag_db_created=0
if [ -d "/var/lib/mysql/$DB_NAME" ];then
    flag_db_created=1
    log_info "The database \`${DB_NAME}\` is already created"
fi


#\`FOR SQL identifiers (databases, tables, columns)\` 
#-u = --user= / -p = --password= / -eq means equal
if [ "$flag_db_created" -eq 0 ]; then
  log_ok "Creating database/user..."

  # creates the database and users / their privileges
  mysql -u root <<SQL
CREATE DATABASE \`${DB_NAME}\`;
CREATE USER IF NOT EXISTS '${DB_USER}'@'localhost' IDENTIFIED BY '${DB_PASSWORD}';
GRANT ALL PRIVILEGES ON \`${DB_NAME}\`.* TO '${DB_USER}'@'%' IDENTIFIED BY '${DB_PASSWORD}';
ALTER USER 'root'@'localhost' IDENTIFIED BY '${DB_ROOT_PASSWORD}';
FLUSH PRIVILEGES;
SQL

  mysqladmin -u root -p"${DB_ROOT_PASSWORD}" shutdown
fi

# run with --user=mysql and not root for security reasons
exec mariadbd --user=mysql
