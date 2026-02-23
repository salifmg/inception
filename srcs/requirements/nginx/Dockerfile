# Penultimate version of Alpine
FROM alpine:3.22

# Installer NGINX   | &&   PTETR OPENSSL EN PLUSTARD
RUN apk update && apk upgrade \
    && apk add --no-cache nginx openssl \
    && apk add --no-cache curl \
    && rm -rf /var/lib/apt/lists/* 

# Install / set the application dependencies
COPY /conf/nginx.conf /etc/nginx/nginx.conf

# Copier les fichiers de l'application
WORKDIR /app
COPY . /app

# Set port as exposed
EXPOSE 443

COPY ./tools/create_ssl.sh ./

# jsp si besoin des 2 premier dossiers
RUN mkdir -p /var/cache/nginx /var/run  /etc/nginx/ssl

RUN  chmod +x ./create_ssl.sh

CMD ["./create_ssl.sh"]




# # NOT TO DO SINCE TAKING AN ALREADY EXISTING NGINX IMAGE
# FROM nginx:alpine3.22

# # set working directory
# WORKDIR /app

# # Install / set the application dependencies
# # COPY /conf/nginx.conf /etc/nginx/nginx.conf

# #testing
# # <page wordpress>
# COPY index.html /usr/share/nginx/html

# # Set port as exposed
# EXPOSE 80

# # Copy in the source code
# COPY . /app

# # LAUNCH NGINX ON FOURGROUND
# CMD ["nginx", "-g", "daemon off;"]
