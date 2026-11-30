#!/bin/bash
# VM2 - DNS (bind9) e servidor web (apache)
# rodar como root, no console da VM
set -e

# instala tudo antes de trocar o IP (ainda pega internet pelo DHCP)
apt update
apt install -y bind9 bind9-dnsutils apache2 curl

hostnamectl set-hostname ns-web
echo "192.168.10.10 ns-web.cardeal.local ns-web" >> /etc/hosts

# DNS
cp named.conf.options named.conf.local db.cardeal.local db.192.168.10 /etc/bind/
named-checkconf
named-checkzone cardeal.local /etc/bind/db.cardeal.local
named-checkzone 10.168.192.in-addr.arpa /etc/bind/db.192.168.10
systemctl restart named

# Web
cp ../web/index.html /var/www/html/index.html
cp ../web/cardeal.conf /etc/apache2/sites-available/
a2dissite 000-default
a2ensite cardeal
systemctl reload apache2

# IP fixo. Desliga a placa antes de trocar o arquivo, senao o dhcpcd
# apaga o resolv.conf no proximo boot
ifdown enp0s3
cat > /etc/network/interfaces <<FIM
source /etc/network/interfaces.d/*

auto lo
iface lo inet loopback

auto enp0s3
iface enp0s3 inet static
    address 192.168.10.10/24
    gateway 192.168.10.1
FIM
ifup enp0s3
echo "search cardeal.local" > /etc/resolv.conf
echo "nameserver 127.0.0.1" >> /etc/resolv.conf

# testes
dig www.cardeal.local
curl -I http://www.cardeal.local
