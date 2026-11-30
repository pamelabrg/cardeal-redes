#!/bin/bash
# VM4 - cliente (Xfce). Rodar como root
apt update
apt install -y wireshark tshark thunderbird firefox-esr smbclient cifs-utils bind9-dnsutils curl swaks
usermod -aG wireshark pamela

# o desktop vem com avahi (mDNS), que tambem tenta responder nomes .local.
# deixa so arquivo + DNS
sed -i 's/^hosts:.*/hosts:          files dns/' /etc/nsswitch.conf
systemctl disable --now avahi-daemon.service avahi-daemon.socket
