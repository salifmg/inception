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

ENTRYPOINT ["create_ssl.sh"]

# LAUNCH NGINX ON FOURGROUND (PID 1)
CMD ["nginx", "-g", "daemon off;"] 



# # NOT TO DO SINCE TAKING AN ALREADY EXISTING NGINX IMAGE
# FROM nginx:alpine3.22
