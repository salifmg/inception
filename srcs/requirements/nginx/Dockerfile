# Penultimate version of Alpine
FROM alpine:3.22

# Installer NGINX
RUN apk add --no-cache nginx

# Copier les fichiers de l'application
WORKDIR /app
COPY . /app

# Set port as exposed
EXPOSE 80

# Créer le dossier pour les logs et pid de nginx
RUN mkdir -p /var/cache/nginx /var/run

# LAUNCH NGINX ON FOURGROUND
CMD ["nginx", "-g", "daemon off;"]



# # NOT TO DO SINCE WE TAKE AN ALREADY EXISTING NGINX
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




# for DB or Wordpress
# # Setup an app user so the container doesn't run as the root user
# RUN useradd app
# USER app
