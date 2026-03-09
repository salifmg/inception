# USER_DOC

## Objectif
Ce document explique l'usage basique de la plateforme pour:
- un utilisateur final (navigation du site)
- un administrateur WordPress (connexion, gestion des accès)

## 1. Démarrer / arrêter la stack

Depuis la racine du projet:

```bash
make
```

Cette commande démarre `nginx`, `wordpress` et `mariadb`.

Pour arrêter:

```bash
make down
```

Pour redémarrer:

```bash
make restart
```

## 2. Accéder au site et au panneau admin

Prérequis local:
- avoir `127.0.0.1 smagassa.42.fr` dans `/etc/hosts`

Accès site:

```txt
https://smagassa.42.fr
```

Accès administration WordPress:

```txt
https://smagassa.42.fr/wp-admin
```

Utiliser les identifiants administrateur définis dans `secrets/credentials.txt`:
- `ADMIN_USER`
- `ADMIN_PASSWORD`

## 3. Gérer les informations d'identification

Les identifiants sont stockés dans:
- `secrets/credentials.txt` (comptes WordPress)
- `secrets/db_password.txt` (mot de passe utilisateur DB)
- `secrets/db_root_password.txt` (mot de passe root DB)

Variables attendues dans `secrets/credentials.txt`:

```txt
ADMIN_USER=...
ADMIN_PASSWORD=...
ADMIN_EMAIL=...
CREATED_USER=...
USER_PASSWORD=...
USER_EMAIL=...
```

Après modification des secrets, appliquer un redémarrage propre:

```bash
make down
make
```

Pour changer le mot de passe admin depuis WordPress:
1. Aller sur `/wp-admin`
2. `Utilisateurs` -> `Tous les utilisateurs`
3. Éditer le compte admin et définir un nouveau mot de passe

## 4. Basic checks

Vérifier que les services tournent:

```bash
make container
```

Vérifier les logs:

```bash
make log
```

Vérifier l'accès HTTPS:
- ouvrir `https://smagassa.42.fr`
- la page WordPress doit répondre

Vérifier la base de données:

```bash
make database
```

La commande doit afficher les bases, les tables WordPress et les utilisateurs.