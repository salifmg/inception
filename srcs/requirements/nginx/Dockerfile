# Penultimate version of Alpine
FROM alpine:3.22

# Install Nginx, openssl (to create keys), curl to debug and deletes apt cache
RUN apk update && apk upgrade \
    && apk add --no-cache nginx openssl \
    && apk add --no-cache curl \
    && rm -rf /var/lib/apt/lists/* 

# Install / set the application dependencies
COPY /conf/nginx.conf /etc/nginx/nginx.conf

# Create folder which will be started at (wont be root)
WORKDIR /app

# Copies files from dockerfile directory
COPY . /app

# Copies the script that we want to execute to the container
COPY ./tools/create_ssl.sh ./

RUN mkdir -p /var/cache/nginx /var/run  /etc/nginx/ssl

# give the right to execute
RUN  chmod +x ./create_ssl.sh

ENTRYPOINT ["./create_ssl.sh"]  

# LAUNCH NGINX ON FOURGROUND (PID 1)
CMD ["nginx", "-g", "daemon off;"] 


# # NOT TO DO SINCE TAKING AN ALREADY EXISTING NGINX IMAGE
# FROM nginx:alpine3.22
