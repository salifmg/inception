*This project has been created as part of the 42 curriculum by smagassa*

# Inception
Le but de ce projet est de creer une machine virtuelle, et de faire en sorte qu'elle puisse heberger un site wordpress en utilisant des dockers.\
Pour accompagner ce service, la creation de sa base de donnees et un serveur web lancé localement

# Table of contents
- [Description](github.com/Rageven/inception/blob/main/README.md#Description) 
- [Instructions](github.com/Rageven/inception/blob/main/README.md#Instructions)
- [Resources](github.com/Rageven/inception/blob/main/README.md#Resources)
    -    [Links](github.com/Rageven/inception/blob/main/README.md#Références-techniques)
    -    [AI utilisation](github.com/Rageven/inception/blob/main/README.md#Utilisation-de-l'IA)
- [Project description](github.com/Rageven/inception/blob/main/README.md#Project-description)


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
- Youtube Docker Guide: https://www.youtube.com/watch?v=DQdB7wFEygo
- Youtube Container / VM difference explaination: https://www.youtube.com/watch?v=aN4PCILrbBg 
---

- NGINX Docs: https://nginx.org/en/docs/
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

### Utilisation de l'IA
L'IA a été utilisée comme assistant technique pour:
- structurer et clarifier la documentation du projet
- vérifier la cohérence entre `docker-compose.yml`, `Makefile` et scripts de setup
- reformuler les instructions pour faciliter la reproductibilité

L'implémentation, les choix de configuration et les tests restent sous contrôle humain.

## Project description
h