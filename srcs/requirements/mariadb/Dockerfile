# Penultimate version of Alpine
FROM debian:bookworm

# Installer MARIADB
RUN apt update -y && apt upgrade -y \
    && apt-get install mariadb-server -y

# fichier de configuration de MariaDB
COPY conf/my.cnf /etc/mysql/mariadb.conf.d/50-server.cnf

COPY /tools/sql.sh ./

RUN  chmod +x ./sql.sh

CMD ["./setup_db.sh"]
