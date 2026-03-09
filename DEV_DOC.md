# DEV_DOC

## Objectif
Ce document fournit les instructions techniques pour un développeur qui doit lancer, maintenir et diagnostiquer la stack `Inception`.

## 1. Prérequis
- OS Linux/macOS (ou VM Linux 42)
- Docker Engine + Docker Compose plugin
- `make`
- Accès en écriture au projet

Vérifications rapides:

```bash
docker --version
docker compose version
make --version
```

## 2. Setup

### 2.1 Cloner et se placer dans le repo
```bash
git clone <repo-url>
cd salif
```

### 2.2 Définir le domaine local
Ajouter dans `/etc/hosts`:

```txt
127.0.0.1 smagassa.42.fr
```

### 2.3 Créer les secrets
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

### 2.4 Créer l'environnement Compose
Créer `srcs/.env`:

```env
DOMAIN_NAME=smagassa.42.fr

DB_NAME=smagassa_db
DB_USER=smagassa
DB_HOST=mariadb
DB_PORT=3306

MYSQL_PASSWORD_FILE=/run/secrets/db_password
MYSQL_ROOT_PASSWORD_FILE=/run/secrets/db_root_password
CREDENTIALS_FILE=/run/secrets/credentials
```

### 2.5 Build et lancement initial
```bash
make
```

Stack lancée:
- `nginx` en `443`
- `wordpress` (PHP-FPM) en interne `9000`
- `mariadb` en interne `3306`

## 3. Utilisation Makefile

Commandes principales:
- `make` : build + up (`docker compose up --build -d --wait`)
- `make down` : stoppe la stack
- `make restart` : redémarre les services
- `make log` : logs agrégés des services
- `make container` : liste les conteneurs actifs
- `make image` : liste les images locales
- `make network` : liste les réseaux Docker
- `make inspect` : inspecte le réseau `inception`
- `make mountpoint` : affiche les chemins de montage des volumes
- `make database` : exécute des checks SQL (DB, tables, `wp_users`)
- `make clean` : `down` + suppression images
- `make fclean` : nettoyage complet (images, volumes, cache)
- `make re` : rebuild complet (`clean` puis `make`)

Commande d’aide:

```bash
make cmd
```

## 4. Docker Compose Commands

Le projet s’appuie sur `srcs/docker-compose.yml`. Pour déboguer sans Makefile:

```bash
cd srcs
docker compose up --build -d --wait
docker compose ps
docker compose logs -f
docker compose restart
docker compose down
```

Checks ciblés:

```bash
docker compose exec nginx nginx -t
docker compose exec mariadb mariadb-admin ping -h localhost -uroot -p"$(cat ../secrets/db_root_password.txt)"
docker compose exec wordpress php-fpm8.2 -t
```

## 5. Data Persistence

La persistance est assurée par 2 volumes nommés dans Compose:
- `mariadb_data` -> `/var/lib/mysql`
- `wordpress_data` -> `/var/www/html`

Implications:
- `make down` ne supprime pas les données
- `make clean` ne supprime pas les volumes
- `make fclean` supprime les volumes et entraîne la perte des données persistées

Inspection:

```bash
make mountpoint
docker volume ls
docker volume inspect mariadb_data wordpress_data
```

## 6. Dépannage rapide
- Site inaccessible: vérifier `/etc/hosts`, puis `make log`
- Erreur DB WordPress: vérifier `srcs/.env` et `secrets/db_password.txt`
- Login admin impossible: vérifier `secrets/credentials.txt`, redémarrer la stack (`make down && make`)
- Conteneur KO: `make container` puis logs ciblés avec `docker compose logs <service>` depuis `srcs/`