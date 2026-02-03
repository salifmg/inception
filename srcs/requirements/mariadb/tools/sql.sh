#!/bin/bash
# stops if theres an error
set -e

service mariadb start;

#test variables locales (de l'env)
: "${DB_NAME:?missing DB_NAME}"
: "${DB_USER:?missing DB_USER}"
: "${DB_PASSWORD:?missing DB_PASSWORD}"
: "${DB_ROOT_PASSWORD:?missing DB_ROOT_PASSWORD}"


#SOCKET ET PID
mkdir -p /run/mysqld /var/lib/mysql
#JSP prq pr le 2eme 
chown -R mysql:mysql /run/mysqld /var/lib/mysql

#fi for end
flag_db_created=0
# -d pour check si dossier cree / pour les fichiers -f
if [ -d "/var/lib/mysql/$DB_NAME" ];then
    flag_db_created=1
fi

if [ "$flag_db_created" -eq 0 ]; then
#\`FOR SQL identifiers (databases, tables, columns)\` 
mysql --protocol=socket --socket=/run/mysqld/mysqld.sock -u root <<SQL
CREATE DATABASE \`${DB_NAME}\`;
CREATE USER IF NOT EXISTS '${DB_USER}'@'localhost' IDENTIFIED BY '${DB_PASSWORD}';
GRANT ALL PRIVILEGES ON \`${DB_NAME}\`.* TO '${DB_USER}'@'%' IDENTIFIED BY '${DB_PASSWORD}';
ALTER USER 'root'@'localhost' IDENTIFIED BY '${DB_ROOT_PASSWORD}';
FLUSH PRIVILEGES;
SQL

mysqladmin -protocol=socket --socket=/run/mysqld/mysqld.sock -u root -p"${DB_ROOT_PASSWORD}" shutdown
fi

exec mariadbd --user=mysql --datadir=/var/lib/mysql --socket=/run/mysqld/mysqld.sock
