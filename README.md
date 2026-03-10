*This project has been created as part of the 42 curriculum by smagassa*

# Inception
Le but de ce projet est de creer une machine virtuelle, et de faire en sorte qu'elle puisse heberger un site wordpress en utilisant des dockers.\
Pour accompagner ce service, la creation de sa base de donnees et un serveur web lancé localement

# Table of contents
- [Description](#description) 
- [Instructions](#instructions)
- [Resources](#ressources)
    -    [Links](#références-techniques)
    -    [AI utilisation](#utilisation-de-lia)
- [Project description](#project-description)


## Description
Ce projet déploie une stack web conteneurisée avec Docker Compose:
- `nginx` (TLS en `443`)
- `wordpress` (PHP-FPM)
- `mariadb`

Le tout est orchestré via le `Makefile`, avec des volumes persistants (`wordpress_data`, `mariadb_data`) et un réseau dédié (`inception`).

## Instructions
### 1. Prérequis
- Docker + Docker Compose installés
- `make` installé

### 2. Ajouter le domaine local
Ajouter cette ligne dans `/etc/hosts`:

```txt
127.0.0.1 smagassa.42.fr
```

### 3. Créer les secrets
Créer un dossier `secrets/` à la racine:

```bash
mkdir -p secrets
```

Créer les fichiers suivants:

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

### 4. Créer `.env`
Créer le fichier via la cmd `srcs/.env` et lui attribuer comme contenu:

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

### 5. Lancer le projet

```bash
make
```

Puis ouvrir:

```txt
https://smagassa.42.fr
```

### 6. Commandes utiles
- `make` : cree des images de tout les services, et les execute pour cree des containers
- `make down` : stoppe les conteneurs
- `make restart` : redémarre les services
- `make re` : nettoyage des images et relance le make
- `make clean` : stoppe + supprime les images
- `make fclean` : nettoyage complet (images, volumes, cache)
---
- `make log` : affiche les logs Compose
- `make database` : inspecte les DB/tables/utilisateurs WordPress
- `make container` : liste tout les containers etant en execution
- `make image` : liste toutes les images ayant ete crees

## Ressources
### Références techniques
- Docker Docs: https://docs.docker.com/
- Docker Compose Docs: https://docs.docker.com/compose/
- Docker cheat sheet: https://gist.github.com/jpchateau/4efb6ed0587c1c0e37c3
- Youtube Docker Guide: https://www.youtube.com/watch?v=DQdB7wFEygo
- Youtube Container / VM difference explaination: https://www.youtube.com/watch?v=aN4PCILrbBg
- Inception Guide: https://tuto.grademe.fr/inception/
- Guide with no DB implementation in WP : https://www.digitalocean.com/community/tutorials/how-to-install-wordpress-with-docker-compose#installing-wordpress-with-docker-compose
---

- NGINX Docs: https://nginx.org/en/docs/
    - Config file: https://www.nicelydev.com/nginx/comprendre-nginx-conf
---

- MariaDB Docs: https://mariadb.com/kb/en/documentation/
    - MariaDB config file: https://mariadb.com/docs/server/server-management/install-and-upgrade-mariadb/configuring-mariadb/configuring-mariadb-with-option-files/
    - MariaDB connexion: https://mariadb.com/docs/server/server-usage/connecting/mariadb-connecting-guide-1
---

- WordPress CLI Installation: https://make.wordpress.org/cli/handbook/guides/installing/
- WordPress CLI Docs: https://developer.wordpress.org/cli/commands/
    - wp-config file to link with database: https://developer.wordpress.org/cli/commands/config/
    - Setup Admin User: https://developer.wordpress.org/cli/commands/core/
    - Setup Users: https://developer.wordpress.org/cli/commands/user/
- PHP-FMP explaination and inclusion in nginx: https://grafikart.fr/tutoriels/php-fpm-nginx-693
---

- Volumes location: https://evodify.com/change-docker-storage-location/
- How secrets should be implemented : https://docs.docker.com/engine/swarm/secrets/#use-secrets-in-compose
- Network driver's choice : https://docs.docker.com/engine/network/drivers/

### Utilisation de l'IA
L'IA a été utilisée comme assistant technique pour:
- Comprendre le fonctionnement exact de certaines fonctionnalites
- structurer et clarifier la documentation du projet
- vérifier la cohérence entre `docker-compose.yml`, `Makefile` et scripts de setup
- reformuler les instructions pour faciliter la reproductibilité et lisibilite

L'implémentation, les choix de configuration et les tests restent sous contrôle humain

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
- **Docker bridge network**: isolated container network, explicit published ports, safer defaults.

- **Host network**: container shares host network stack, less isolation, potential port conflicts.

Docker bridge network, with controlled exposure of HTTPS only.



### Docker Volumes vs Bind Mounts
- **Volumes**: Docker-managed storage with stable lifecycle and easier service wiring.
- **Bind mounts**: direct host path mapping, useful when a host path is required by the subject.

named volumes using `driver_opts` bind to `/home/<login>/data/mariadb` and `/home/<login>/data/wordpress`.
