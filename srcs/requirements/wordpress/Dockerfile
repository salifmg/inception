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
    && apt-get install -y php php-cli php-mysql \
    && apt-get install php-fpm \
    && wget https://fr.wordpress.org/latest-fr_FR.tar.gz -O /tmp/wp.tar.gz | tar zx -C /var/www/html/ \
    && mv /var/www/wordpress/* /var/www/html/ \
	&& rm -rf /var/www/wordpress /tmp/wp.tar.gz /var/lib/apt/lists/*
    #PTETRE A LA ROOT LE WORDPRESS DONC RM -rf wordpress/


# RUN chown -R www-data.www-data /var/www/html/wordpress
# OU 
# RUN chown -R www-data.www-data /var/www/html/

# RUN chmod -R 755 /var/www/html/wordpress
# OU
# RUN sudo find /var/www/html/ -type f -exec chmod 644 {} \;
# RUN sudo find /var/www/html/ -type d -exec chmod 755 {} \;

EXPOSE 9000

CMD exec bash

