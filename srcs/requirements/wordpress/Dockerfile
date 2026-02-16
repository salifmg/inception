# for DB or Wordpress
# # Setup an app user so the container doesn't run as the root user
# RUN useradd app
# USER app

FROM debian:bookworm

# Install additional PHP extensions if needed
# RUN install_packages php7.4-zip php7.4-mbstring

WORKDIR /app

# RUN mkdir -p /srv/www UBUNTU

#php8.2 and not 8.3 even if latest stable because the one most suited for this debian vers
RUN apt-get update -y && apt-get upgrade -y \
    wget \
    tar \
    php php-cli php-mysql \
    php-fpm

RUN wget https://fr.wordpress.org/latest-fr_FR.tar.gz -O /tmp/wp.tar.gz \
    && tar xf /tmp/wp.tar.gz -C /var/www/ \
    && mv /var/www/wordpress/* /var/www/html/ \
	&& rm -rf /var/www/wordpress /tmp/wp.tar.gz /var/lib/apt/lists/*

#jsp le quel
RUN chown www-data:www-data /var/www/html/ -R
# RUN chown root:root /var/www/html/ -R

# Installer WP-CLI (jsp trop prq, facilite gestion jcrois)
RUN wget /usr/local/bin/wp https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar

# RUN chown -R www-data.www-data /var/www/html/wordpress
# OU 
# RUN chown -R www-data.www-data /var/www/html/

# RUN chmod -R 755 /var/www/html/wordpress
# OU
# RUN sudo find /var/www/html/ -type f -exec chmod 644 {} \;
# RUN sudo find /var/www/html/ -type d -exec chmod 755 {} \;

EXPOSE 9000


#faire manuellement dans script (USER SMAGASSA ET ROOT)
# wp-config.php
# RUN cp wp-config-sample.php wp-config.php

CMD ["$@", "bash"]
