# Penultimate version of Alpine
FROM debian:bookworm

# Installer MARIADB
RUN apt update -y && apt upgrade -y \
    && apt-get install mariadb-server -y \
    && rm -rf /var/lib/apt/lists/* 

# Set port as exposed
EXPOSE 3306

# fichier de configuration de MariaDB
COPY conf/my.cnf /etc/mysql/mariadb.conf.d/50-server.cnf

COPY /tools/setup_db.sh ./

RUN  chmod +x ./setup_db.sh

CMD ["./setup_db.sh"]
