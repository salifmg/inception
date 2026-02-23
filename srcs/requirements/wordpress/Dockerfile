# for DB or Wordpress
# # Setup an app user so the container doesn't run as the root user
# RUN useradd app
# USER app

FROM debian:bookworm

WORKDIR /app

# RUN mkdir -p /srv/www UBUNTU only

#php8.2 and not 8.3 even if latest stable because the one most suited for this debian vers
RUN apt-get update -y && apt-get install -y \
    wget \
    tar \
    php php-cli php-mysql \
    php-fpm \
    mariadb-client

RUN wget https://fr.wordpress.org/latest-fr_FR.tar.gz -O /tmp/wp.tar.gz \
    && tar xf /tmp/wp.tar.gz -C /var/www/ \
    && mv /var/www/wordpress/* /var/www/html/ \
	&& rm -rf /var/www/wordpress /tmp/wp.tar.gz /var/lib/apt/lists/*

# Installer WP-CLI 
RUN wget https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar

RUN chmod +x wp-cli.phar \
    && mv wp-cli.phar /usr/local/bin/wp

#REACTIVE APRES
# RUN chown www-data:www-data /var/www/html/ -R 

# RUN find /var/www/html -type f -exec chmod 644 {} + \
#  && find /var/www/html -type d -exec chmod 755 {} +

EXPOSE 9000

COPY ./tools/initialize_wp.sh ./

RUN  chmod +x ./initialize_wp.sh

RUN sed -i 's|^listen = .*|listen = 0.0.0.0:9000|g' /etc/php/8.2/fpm/pool.d/www.conf \
    && sed -i '/^listen\.allowed_clients\s*=/d' /etc/php/8.2/fpm/pool.d/www.conf

CMD ["./initialize_wp.sh"]
# CMD ["$@", "bash"]
