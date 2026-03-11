# Penultimate version of Alpine
FROM debian:bookworm

# Install MariaDB and deletes apt cache
RUN apt update -y && apt upgrade -y \
    && apt-get install mariadb-server -y \
    && rm -rf /var/lib/apt/lists/* 

# Set port as exposed (is accessible via other containers) (in .yml file, useless here)
EXPOSE 3306

# config folder of MariaDB
COPY ./conf/my.cnf /etc/mysql/mariadb.conf.d/50-server.cnf

COPY /tools/setup_db.sh ./

RUN  chmod +x ./setup_db.sh

CMD ["./setup_db.sh"]
