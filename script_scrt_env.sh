#THE FOLDER SHOULDN'T NORMALY BE SHOWN, BUT POSSIBLE SINCE NOT REAL DATAS
#!/bin/sh
set -eu

# Faire en sorte que les nouveaux fichiers soient privés par défaut
umask 077

# Créer les répertoires
mkdir -p secrets srcs

# Écrire les fichiers de secrets et .env (écrase s'ils existent)
cat > secrets/credentials.txt <<'EOF'
-----WP ADMIN-----
ADMIN_USER=smagassa
ADMIN_PASSWORD=LoBalperMbadf4-_!
ADMIN_EMAIL=smag11111@student42.fr

-----WP USER-----
CREATED_USER=random
USER_PASSWORD=LoBalperMbadf4-_2!
USER_EMAIL=smag498468@student42.fr
EOF

cat > secrets/db_password.txt <<'EOF'
Abat_tufum!
EOF

cat > secrets/db_root_password.txt <<'EOF'
Abat_tufum2!
EOF

cat > srcs/.env <<'EOF'
DOMAIN_NAME=smagassa.42.fr
WP_PORT=443

DB_NAME=smagassa_db
DB_USER=smagassa

DB_HOST=mariadb
DB_PORT=3306

MYSQL_PASSWORD_FILE=/run/secrets/db_password
MYSQL_ROOT_PASSWORD_FILE=/run/secrets/db_root_password
CREDENTIALS_FILE=/run/secrets/credentials
EOF

#NOT NECESSARY BUT GREAT ADDITION
# Permissions : dossier 700, fichiers 600
chmod 700 secrets
chmod 600 secrets/*
chmod 600 srcs/.env

#NOT ALWAYS NECESSARY
# Protéger contre le commit accidentel (ajoute à .gitignore si pas déjà présent)
# grep -qxF "/srcs/.env" .gitignore 2>/dev/null || printf '%s\n' "/srcs/.env" >> .gitignore
# grep -qxF "/secrets/" .gitignore 2>/dev/null || printf '%s\n' "/secrets/" >> .gitignore

echo "[OK] secrets and srcs/.env created with strict permissions."
