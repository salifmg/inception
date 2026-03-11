# DEV_DOC

## Objective
This document provides technical instructions for a developer who needs to run, maintain, and troubleshoot the `Inception` stack.

## 1. Prerequisites
- Linux-based OS
- Docker Engine + Docker Compose plugin
- `make`
- Write access to the project
- Install `git-all`

Quick checks:

```bash
docker --version
docker compose version
make --version
```

## 2. Setup

### 2.1 Clone and move into the repository
```bash
git clone <repo-url> salif
cd salif
```

### 2.2 Set the local domain
Add to `/etc/hosts`:

```txt
127.0.0.1 smagassa.42.fr
```

### 2.3 Define volume storage location (mountpoint)
- Go to the `/etc/docker` directory
- Create the `daemon.json` file (to configure where volumes are stored)
- Add:

```txt
{
    "data-root": "home/smagassa/data/docker"
}
```

Then restart Docker so it applies the new daemon configuration

```
sudo systemctl restart docker
```

### 2.4 Create secrets
```bash
mkdir -p secrets
```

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
ADMIN_USER=admin
ADMIN_PASSWORD=admin_password
ADMIN_EMAIL=admin@example.com
CREATED_USER=user42
USER_PASSWORD=user_password
USER_EMAIL=user@example.com
```

### 2.5 Create the Compose environment
Create `srcs/.env`:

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

### 2.6 Build and initial startup
```bash
make
```

Running stack:
- `nginx` on `443`
- `wordpress` (PHP-FPM) internally on `9000`
- `mariadb` internally on `3306`

## 3. Makefile usage

Main commands:
- `make` : build + up (`docker compose up --build -d --wait`)
- `make down` : stops the stack
- `make restart` : restarts services
- `make log` : aggregated service logs
- `make container` : lists active containers
- `make image` : lists local images
- `make network` : lists Docker networks
- `make inspect` : inspects the `inception` network
- `make mountpoint` : shows volume mount paths
- `make database` : runs SQL checks (DB, tables, `wp_users`)
- `make clean` : `down` + remove images
- `make fclean` : full cleanup (images, volumes, cache)
- `make re` : full rebuild (`clean` then `make`)

Help command:

```bash
make cmd
```

## 4. Docker Compose Commands

The project relies on `srcs/docker-compose.yml`. To debug without the Makefile:

```bash
cd srcs
docker compose up --build -d --wait
docker compose ps
docker compose logs -f
docker compose restart
docker compose down
```

Targeted checks:

```bash
docker compose exec nginx nginx -t
docker compose exec mariadb mariadb-admin ping -h localhost -uroot -p"$(cat ../secrets/db_root_password.txt)"
docker compose exec wordpress php-fpm8.2 -t
```

## 5. Data Persistence

Persistence is ensured by 2 named volumes in Compose:
- `mariadb_data` -> `/var/lib/mysql`
- `wordpress_data` -> `/var/www/html`

Implications:
- `make down` does not delete data (cache)
- `make clean` does not delete volumes
- `make fclean` deletes volumes and causes loss of persisted data

Inspection:

```bash
make mountpoint
make volume / docker volume ls
make inspect / docker volume inspect mariadb_data wordpress_data
```

## 6. Quick troubleshooting
- Site unreachable: check `/etc/hosts`, then `make log`
- WordPress DB error: check `srcs/.env` and `secrets/db_password.txt`
- Admin login fails: check `secrets/credentials.txt`, restart the stack (`make down && make`)
- Container down: run `make container`, then targeted logs with `docker compose logs <service>` from `srcs/`