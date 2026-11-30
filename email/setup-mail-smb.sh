#!/bin/bash
# VM3 - e-mail (postfix + dovecot) e arquivos (samba)
# rodar como root, no console da VM
set -e

apt update
apt install -y postfix dovecot-imapd samba smbclient swaks
# na instalacao do postfix: "Site da Internet", nome do e-mail: cardeal.local

hostnamectl set-hostname mail
echo "192.168.10.20 mail.cardeal.local mail" >> /etc/hosts

# Postfix (SMTP)
postconf -e 'myhostname = mail.cardeal.local'
postconf -e 'mydomain = cardeal.local'
postconf -e 'myorigin = $mydomain'
postconf -e 'mydestination = $myhostname, $mydomain, localhost.$mydomain, localhost'
postconf -e 'mynetworks = 127.0.0.0/8, 192.168.10.0/24'
postconf -e 'inet_protocols = ipv4'
postconf -e 'home_mailbox = Maildir/'
postconf -e 'smtpd_banner = $myhostname ESMTP Cardeal'
systemctl restart postfix

# Dovecot (IMAP)
cp dovecot-cardeal.conf /etc/dovecot/conf.d/99-cardeal.conf
systemctl restart dovecot

# usuarios: o mesmo login serve para e-mail e samba
groupadd -f funcionarios
for u in joao maria; do
    useradd -m -s /bin/bash $u
done
for u in pamela joao maria; do
    usermod -aG funcionarios $u
    echo "$u:cardeal123" | chpasswd
    (echo cardeal123; echo cardeal123) | smbpasswd -a -s $u
done

# Samba
mkdir -p /srv/samba/producao
chgrp funcionarios /srv/samba/producao
chmod 2770 /srv/samba/producao
cp ../smb/smb.conf /etc/samba/smb.conf
testparm -s
systemctl restart smbd

# IP fixo (mesmo esquema da VM2)
ifdown enp0s3
cat > /etc/network/interfaces <<FIM
source /etc/network/interfaces.d/*

auto lo
iface lo inet loopback

auto enp0s3
iface enp0s3 inet static
    address 192.168.10.20/24
    gateway 192.168.10.1
FIM
ifup enp0s3
echo "search cardeal.local" > /etc/resolv.conf
echo "nameserver 192.168.10.10" >> /etc/resolv.conf

# teste: e-mail do joao para a pamela
swaks --to pamela@cardeal.local --from joao@cardeal.local --server 127.0.0.1
