#!/bin/bash
# /etc/network/iptables.sh
# Script pare-feu complet — Agence BANKORA
# Université de Bourgogne — SR2 2025/2026
#
# Usage : bash firewall/iptables.sh
# Pour persistance : ajouter "post-up bash /etc/network/iptables.sh"
#                   dans /etc/network/interfaces sur ens1f0

echo "=== Application du pare-feu BANKORA ==="

# ============================================================
# 1. Nettoyage des règles existantes
# ============================================================
iptables -F
iptables -X
iptables -t nat -F
iptables -t nat -X
iptables -t mangle -F
iptables -t mangle -X

# ============================================================
# 2. Politique par défaut : tout bloquer en entrée et transit
# ============================================================
iptables -P INPUT DROP
iptables -P FORWARD DROP
iptables -P OUTPUT ACCEPT

# ============================================================
# 3. Loopback — obligatoire pour le fonctionnement local
# ============================================================
iptables -A INPUT  -i lo -j ACCEPT
iptables -A OUTPUT -o lo -j ACCEPT

# ============================================================
# 4. Connexions établies et associées — ne pas casser les sessions
# ============================================================
iptables -A INPUT -m state --state ESTABLISHED,RELATED -j ACCEPT

# ============================================================
# 5. Réseau IEM — Administration et accès Internet du labo
# ============================================================
iptables -A INPUT -p tcp -s 172.31.20.0/24 --dport 22  -j ACCEPT  # SSH
iptables -A INPUT -p tcp -s 172.31.20.0/24 --dport 80  -j ACCEPT  # HTTP
iptables -A INPUT -p tcp -s 172.31.20.0/24 --dport 443 -j ACCEPT  # HTTPS

# ============================================================
# 6. Réseau d'interconnexion — Communication inter-agences
# ============================================================
iptables -A INPUT -p tcp -s 192.168.0.0/24 --dport 22  -j ACCEPT  # SSH
iptables -A INPUT -p tcp -s 192.168.0.0/24 --dport 80  -j ACCEPT  # HTTP
iptables -A INPUT -p tcp -s 192.168.0.0/24 --dport 443 -j ACCEPT  # HTTPS

# ============================================================
# 7. Réseau privé de l'agence — Services internes
# ============================================================
iptables -A INPUT -p tcp -s 10.3.12.0/24 --dport 22   -j ACCEPT  # SSH
iptables -A INPUT -p tcp -s 10.3.12.0/24 --dport 80   -j ACCEPT  # HTTP
iptables -A INPUT -p tcp -s 10.3.12.0/24 --dport 443  -j ACCEPT  # HTTPS
iptables -A INPUT -p tcp -s 10.3.12.0/24 --dport 3306 -j ACCEPT  # MariaDB
iptables -A INPUT -p tcp -s 10.3.12.0/24 --dport 5432 -j ACCEPT  # PostgreSQL

# DHCP
iptables -A INPUT -p udp -s 10.3.12.0/24 --dport 67:68 -j ACCEPT

# LDAP
iptables -A INPUT -p tcp -s 10.3.12.0/24 --dport 389 -j ACCEPT
iptables -A INPUT -p udp -s 10.3.12.0/24 --dport 389 -j ACCEPT

# DNS
iptables -A INPUT -p tcp -s 10.3.12.0/24 --dport 53  -j ACCEPT
iptables -A INPUT -p udp -s 10.3.12.0/24 --dport 53  -j ACCEPT

# ============================================================
# 8. ICMP (ping) — autorisé depuis toutes les zones
# ============================================================
iptables -A INPUT -p icmp -j ACCEPT

# ============================================================
# 9. FORWARD — Réseau privé vers serveur Samba (inter-agences)
# ============================================================
iptables -A FORWARD -s 10.3.11.0/24 -d 172.31.20.0/24 -p tcp --dport 445     -j ACCEPT  # SMB
iptables -A FORWARD -s 10.3.11.0/24 -d 172.31.20.0/24 -p tcp --dport 139     -j ACCEPT  # NetBIOS session
iptables -A FORWARD -s 10.3.11.0/24 -d 172.31.20.0/24 -p udp --dport 137:138 -j ACCEPT  # NetBIOS name

# FORWARD — Réseau privé vers Internet
iptables -A FORWARD -s 10.3.12.0/24 -p tcp --dport 80  -j ACCEPT
iptables -A FORWARD -s 10.3.12.0/24 -p tcp --dport 443 -j ACCEPT
iptables -A FORWARD -s 10.3.12.0/24 -p udp --dport 53  -j ACCEPT
iptables -A FORWARD -s 10.3.12.0/24 -p tcp --dport 53  -j ACCEPT
iptables -A FORWARD -s 10.3.12.0/24 -p icmp             -j ACCEPT

# Retour des connexions forwardées
iptables -A FORWARD -m state --state ESTABLISHED,RELATED -j ACCEPT

# ============================================================
# 10. NAT — Masquerade pour accès Internet depuis le réseau privé
# ============================================================
iptables -t nat -A POSTROUTING -s 10.3.12.0/24 -o ens1f0 -j MASQUERADE

# ============================================================
# 11. Règle finale — bloquer tout le reste
# ============================================================
iptables -A INPUT -j DROP

echo "=== Pare-feu appliqué avec succès pour l'agence BANKORA ==="
echo ""
echo "Règles actives :"
iptables -L -n --line-numbers
