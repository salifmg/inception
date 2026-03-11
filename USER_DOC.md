# USER_DOC

## Objective
This document explains the basic usage of the platform for:
- an end user (site navigation)
- a WordPress administrator (login, access management)

## 1. Start / stop the stack

From the project root:

```bash
make
```

This command starts `nginx`, `wordpress`, and `mariadb`.

To stop:

```bash
make down
```

To restart:

```bash
make restart
```

## 2. Access the site and admin panel

Local prerequisite:
- have `127.0.0.1 smagassa.42.fr` in `/etc/hosts`

Site access:

```txt
https://smagassa.42.fr
```

WordPress admin access:

```txt
https://smagassa.42.fr/wp-admin
```

Use the administrator credentials defined in `secrets/credentials.txt`:
- `ADMIN_USER`
- `ADMIN_PASSWORD`

## 3. Manage credentials

Credentials are stored in:
- `secrets/credentials.txt` (WordPress accounts)
- `secrets/db_password.txt` (DB user password)
- `secrets/db_root_password.txt` (DB root password)

Expected variables in `secrets/credentials.txt`:

```txt
ADMIN_USER=...
ADMIN_PASSWORD=...
ADMIN_EMAIL=...
CREATED_USER=...
USER_PASSWORD=...
USER_EMAIL=...
```

After changing secrets, apply a clean restart:

```bash
make down && make
```

## 4. Basic checks

Check that services are running:

```bash
make container
```

Check logs:

```bash
make log
```

Check HTTPS access:
- open `https://smagassa.42.fr`
- the WordPress page should respond

Check the database:

```bash
make database
```

The command displays databases, WordPress tables, and users.