#!/bin/bash
# backup/crontab.sh
# Tâches de sauvegarde automatisées — Agence BANKORA
# Université de Bourgogne — SR2 2025/2026
#
# Pour installer : crontab -e  puis coller les lignes ci-dessous
# Ou directement : crontab backup/crontab.sh
#
# Prérequis SSH sans mot de passe :
#   ssh-keygen -t rsa
#   ssh-copy-id utilisateur@aragon.iem

# ============================================================
# CONTENU À COLLER DANS crontab -e
# ============================================================

# Sauvegarde MariaDB — tous les jours à 2h00
# --single-transaction : évite les incohérences pendant la sauvegarde
0 2 * * * mysqldump -u root -p<MOT_DE_PASSE> --all-databases --single-transaction --quick > /bd/mariadb_backup.sql

# Sauvegarde PostgreSQL — tous les jours à 2h00
0 2 * * * pg_dump -U user1 db_user1 > /bd/postgresql_db_user1.sql

# Sauvegarde LDAP — tous les jours à 2h00
# slapcat exporte l'annuaire au format LDIF
0 2 * * * slapcat -b "dc=agence,dc=bankora" -l /root/ldap_backup.ldif

# Sauvegarde /etc vers serveur distant — tous les jours à 15h00
# -a : conserve permissions, liens, etc.
# -v : mode verbeux
# -z : compression
# -e ssh -i : utilise la clé SSH dédiée à la sauvegarde
0 15 * * * rsync -avz -e "ssh -i /root/.ssh/id_rsa_rsync_backup" /etc/ utilisateur@aragon.iem:/home/utilisateur/sauvegarde_etc >> /var/log/rsync_backup.log 2>&1
