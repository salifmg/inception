*This project has been created as part of the 42 curriculum by smagassa*

# Inception
The goal of this project is to create a virtual machine and make it host a WordPress site using Docker containers.\
To support this service, a database and a locally running web server are also set up.

# Table of contents
- [Description](#description) 
- [Instructions](#instructions)
- [Resources](#resources)
    -    [Technical References](#technical-references)
    -    [AI utilization](#ai-utilization)
- [Project description](#project-description)
    -    [Virtual Machines vs Docker](#virtual-machines-vs-docker)
    -    [Secrets vs Environment Variables](#secrets-vs-environment-variables)
    -    [Docker Network vs Host Network](#docker-network-vs-host-network)
    -    [Docker Volumes vs Bind Mounts](#docker-volumes-vs-bind-mounts)
---

## Description
This system administration project focuses on learning the fundamentals of **containerization** with Docker. It involves building and running a small web infrastructure from custom Dockerfiles, with Docker Compose coordinating the services:

- `nginx` (HTTPS only, port `443`)
- `wordpress` (running with PHP-FPM)
- `mariadb`

The stack is managed through the `Makefile` and uses persistent volumes (`wordpress_data`, `mariadb_data`) and a dedicated network (`inception`). This makes common setup and maintenance tasks easier to repeat.

The project explores how to isolate services in containers, connect them through a dedicated Docker network, and preserve data with named volumes. It also covers image building, configuration and secrets management, and the practical differences between containers and virtual machines.

---

## Instructions
### 1. Prerequisites
- Docker + Docker Compose installed
- `make` installed

### 2. Add the local domain
Add this line to `/etc/hosts`:

```txt
127.0.0.1 smagassa.42.fr
```

### 3. Create secrets
Create a `secrets/` directory at the project root:

```bash
mkdir -p secrets
```

Create the following files:

`secrets/db_password.txt`
```txt
mot_de_passe_db
```

`secrets/db_root_password.txt`
```txt
mot_de_passe_root
```

`secrets/credentials.txt`
```txt
-----WP ADMIN-----
ADMIN_USER=admin
ADMIN_PASSWORD=admin_password
ADMIN_EMAIL=admin@example.com
-----WP USER-----
CREATED_USER=user42
USER_PASSWORD=user_password
USER_EMAIL=user@example.com
```

### 4. Create `.env`
Create `srcs/.env` with the following content:

```env
DOMAIN_NAME=smagassa.42.fr
WP_PORT=443

DB_NAME=smagassa_db
DB_USER=smagassa
DB_HOST=mariadb
DB_PORT=3306

MYSQL_PASSWORD_FILE=/run/secrets/db_password
MYSQL_ROOT_PASSWORD_FILE=/run/secrets/db_root_password
CREDENTIALS_FILE=/run/secrets/credentials
```

### 5. Run the project

```bash
make
```

Then open:

```txt
Website access: https://smagassa.42.fr
```
OR
```txt
Admin panel: https://smagassa.42.fr/wp-admin
```

### 6. Useful commands
- `make` : builds images for all services and runs them as containers
- `make down` : stops containers
- `make restart` : restarts services
- `make re` : cleans images and reruns `make`
- `make clean` : stops + removes images
- `make fclean` : full cleanup (images, volumes, cache)
<br />

- `make log` : shows Compose logs
- `make database` : inspects WordPress DB/tables/users
- `make container` : lists all running containers
- `make image` : lists all created images

---

## Resources
### Technical References
- Docker Docs: https://docs.docker.com/
- Docker Compose Docs: https://docs.docker.com/compose/
- Docker cheat sheet: https://gist.github.com/jpchateau/4efb6ed0587c1c0e37c3
- Youtube Docker Guide: https://www.youtube.com/watch?v=DQdB7wFEygo
- Youtube Container / VM difference explaination: https://www.youtube.com/watch?v=aN4PCILrbBg
- Inception Guide: https://tuto.grademe.fr/inception/
- Guide with no DB implementation in WP : https://www.digitalocean.com/community/tutorials/how-to-install-wordpress-with-docker-compose#installing-wordpress-with-docker-compose
<br />

- NGINX Docs: https://nginx.org/en/docs/
    - Config file: https://www.nicelydev.com/nginx/comprendre-nginx-conf
<br />

- MariaDB Docs: https://mariadb.com/kb/en/documentation/
    - MariaDB config file: https://mariadb.com/docs/server/server-management/install-and-upgrade-mariadb/configuring-mariadb/configuring-mariadb-with-option-files/
    - MariaDB connexion: https://mariadb.com/docs/server/server-usage/connecting/mariadb-connecting-guide-1
<br />

- WordPress CLI Installation: https://make.wordpress.org/cli/handbook/guides/installing/
- WordPress CLI Docs: https://developer.wordpress.org/cli/commands/
    - wp-config file to link with database: https://developer.wordpress.org/cli/commands/config/
    - Setup Admin User: https://developer.wordpress.org/cli/commands/core/
    - Setup Users: https://developer.wordpress.org/cli/commands/user/
- PHP-FMP explaination and inclusion in nginx: https://grafikart.fr/tutoriels/php-fpm-nginx-693
<br />

- Volumes location: https://evodify.com/change-docker-storage-location/
- How secrets should be implemented : https://docs.docker.com/engine/swarm/secrets/#use-secrets-in-compose
- Network driver's choice : https://docs.docker.com/engine/network/drivers/

### AI utilization
AI was used as a technical assistant to:
- understand the exact behavior of specific features
- structure and clarify project documentation
- verify consistency between `docker-compose.yml`, `Makefile`, and setup scripts
- rephrase instructions to improve reproducibility and readability

Implementation, configuration choices, and testing remain under human control.

---

## Project description

### Virtual Machines vs Docker
- **Virtual Machines**: bare-metal hypervisor need a server OS so no-go for us, goes over guest OS, heavier resource usage, slower startup, less efficient because goes through hypervisor, stronger OS-level isolation.

- **Docker containers**: share host kernel meaning no performance lost, takes dynamicaly space no need to allocate, lightweight, fast startup, fast to debug, not as secured than VM, load libraries only once (if multiple usage in same container); ideal for service-based development

We choose to use Dockers, because the project requires service orchestration and reproducible environments with lower resources utilization.

<img src="Images/hypervisor-types.png" alt="Sample Image" style="width:49%; height:300;">
<img src="Images/docker-usage.png" alt="Sample Image" style="width:50%; height:300;">


### Secrets vs Environment Variables
- **Environment variables**: easy to use, but sensitive values can leak via process lists (accessed through PID), logs such as git, or inspection output (docker inspect)

- **Docker secrets**: mounted as files at runtime (`/run/secrets/...`), better separation for sensitive data since no direct access

We choose to use both; `secrets` for passwords and sensitive informations and `.env` for non-sensitive config.

<img src="Images/secret-and-env.png" alt="Sample Image" style="width:80¨¨%; height:auto;">


### Docker Network vs Host Network
- **Docker bridge network**: used by default and safer defaults, mostly for local dev, isolated container network, explicit published ports (choose to redirect from which container port to real machine port)

- **Host network**: forbiden in our case, container shares host network, less isolation, potential port conflicts (can't listen to ports in use by host machine)

We choose to use a Docker bridge network, with controlled exposure of HTTPS only.

<p align="center"> <img src="Images/bridge-and-host.png" alt="Sample Image" style="width:80¨¨%; height:auto;">
<img src="Images/chart-of-differences.png" alt="Sample Image" style="width:80¨¨%; height:auto;">


### Docker Volumes vs Bind Mounts
- **Volumes**: Docker-managed storage with stable lifecycle and easier service wiring.

- **Bind mounts**: direct host path mapping, useful when a host path is required by the subject.

We choose to use named volumes even tho we were asked to use an exact host path (Bind mounts werent allowed).\
Making use having to create a config file for the docker deamon (service which executes tasks), which is set to `"home/<login>/data/docker"`, then theres just the need to reload the deamon

<p align="center"> <img src="Images/docker-storages.png" alt="Sample Image" style="width:80¨¨%; height:auto;">
