# 🖥️ Infrastructure Réseau Linux — Agence BANKORA

**Université de Bourgogne — UFR Sciences et Techniques**
**Module SR2 – Systèmes et Réseaux 2 | L3 Informatique – 2025/2026**

> Déploiement complet d'une infrastructure réseau d'entreprise sous **Debian 13**,
> réalisé sur serveur physique dans un environnement de TP universitaire.

---

## 📋 Description

Ce projet simule le déploiement d'une agence nommée **BANKORA**, reliée à d'autres
agences via un réseau d'interconnexion partagé. L'infrastructure est construite de A à Z :
adressage, services réseau, sécurité et authentification centralisée.

---

## 🗂️ Structure du projet

```
linux-network-infrastructure/
├── network/
│   └── interfaces.conf        # Configuration des interfaces réseau (IEM, Interco, Privé)
├── dns/
│   ├── named.conf.local       # Déclaration des zones DNS (master + forward)
│   ├── named.conf.options     # Options BIND9 (forwarders, recursion)
│   ├── db.agence.BANKORA      # Zone directe agence
│   └── db.10.3.12.0           # Zone inverse (PTR)
├── dhcp/
│   └── dhcpd.conf             # Configuration du serveur DHCP
├── apache/
│   ├── web1.conf              # VirtualHost www.bankora (alias /web1)
│   └── web2.conf              # VirtualHost informatique.bankora
├── web/
│   └── index.php              # Page PHP affichant les tables MariaDB + PostgreSQL
├── ldap/
│   └── slapd.conf             # Configuration OpenLDAP
├── samba/
│   └── smb.conf               # Configuration Samba + intégration LDAP
├── firewall/
│   └── iptables.sh            # Script pare-feu complet
├── backup/
│   └── crontab.sh             # Tâches cron (LDAP, BDD, /etc)
└── docs/
    └── rapport.pdf            # Rapport de TP complet
```

---

## 🔧 Services déployés

| Service | Outil | Rôle |
|---|---|---|
| Adressage & Routage | `iproute2`, `/etc/network/interfaces` | IP statiques, routage inter-agences, NAT |
| DNS | `BIND9` | Résolution directe/inverse, forwarders |
| DHCP | `isc-dhcp-server` | Attribution dynamique d'IP sur le réseau privé |
| Serveur Web | `Apache 2.4` + PHP | VirtualHosts, pages utilisateurs, PHP |
| Base de données | `MariaDB` + `PostgreSQL` | SGBD avec partition dédiée `/bd` |
| Annuaire | `OpenLDAP` (slapd) | DIT structuré : Users, Groups, Computers |
| Partage fichiers | `Samba` + `smbldap-tools` | Partages [commun] et [prive] intégrés LDAP |
| Pare-feu | `iptables` | Filtrage, NAT, FORWARD, règles par zone |
| Sauvegarde | `rsync`, `mysqldump`, `slapcat` | Automatisation via cron |

---

## 🌐 Plan d'adressage

| Réseau | Interface | Adresse | Masque |
|---|---|---|---|
| IEM (admin/internet) | `ens1f0` | `<IP_IEM>` | `255.255.255.0` |
| Interconnexion | `ens1f1` | `192.168.0.12` | `255.255.255.224` |
| Réseau privé agence | `ens1f2` | `10.3.12.10` | `255.255.255.0` |

---

## 🌳 Arborescence LDAP (DIT)

```
DC=agence, DC=bankora
├── OU=Users
│   ├── CN=jdupont
│   └── CN=mmartin
├── OU=Groups
│   ├── CN=Domain Users
│   ├── CN=RH
│   └── CN=Developers
└── OU=Computers
    ├── CN=Client1$
    └── CN=Client2$
```

---

## 🚀 Déploiement rapide

### Prérequis
- Debian 13 installé
- Accès root
- Interfaces réseau : `ens1f0`, `ens1f1`, `ens1f2`

### Étapes

```bash
# 1. Réseau
cp network/interfaces.conf /etc/network/interfaces
systemctl restart networking

# 2. DNS
apt install bind9
cp dns/* /etc/bind/
systemctl restart bind9

# 3. DHCP
apt install isc-dhcp-server
cp dhcp/dhcpd.conf /etc/dhcp/
systemctl restart isc-dhcp-server

# 4. Apache + PHP
apt install apache2 php libapache2-mod-php
cp apache/web1.conf /etc/apache2/sites-available/
cp apache/web2.conf /etc/apache2/sites-available/
a2ensite web1.conf web2.conf
systemctl reload apache2

# 5. MariaDB
apt install mariadb-server
mysql_secure_installation

# 6. PostgreSQL
apt install postgresql postgresql-contrib

# 7. LDAP
apt install slapd ldap-utils
cp ldap/slapd.conf /etc/ldap/
systemctl restart slapd

# 8. Samba
apt install samba samba-common smbldap-tools
cp samba/smb.conf /etc/samba/
systemctl restart smbd nmbd

# 9. Pare-feu
chmod +x firewall/iptables.sh
bash firewall/iptables.sh

# 10. Sauvegardes
crontab backup/crontab.sh
```

---

## ⚠️ Notes de sécurité

- Les adresses IP sensibles sont remplacées par `<IP_IEM>`, `<MOT_DE_PASSE>`, etc.
- Ne jamais committer de vrais mots de passe ou clés SSH
- Adapter les placeholders à votre environnement avant déploiement

---

## 👥 Auteurs

Projet réalisé en groupe dans le cadre du module SR2 — Université de Bourgogne (2026).
