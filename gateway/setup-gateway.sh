#!/bin/bash
# VM1 - gateway (NAT) e servidor DHCP
# enp0s3 = WAN (NAT do VirtualBox) / enp0s8 = LAN (rede interna cardeal)
# rodar como root
set -e

apt update
apt install -y nftables isc-dhcp-server

hostnamectl set-hostname gw
echo "192.168.10.1 gw.cardeal.local gw" >> /etc/hosts

# IP fixo na placa da LAN
cat > /etc/network/interfaces.d/lan <<FIM
auto enp0s8
iface enp0s8 inet static
    address 192.168.10.1/24
FIM
ifup enp0s8

# liga o roteamento entre as placas
echo "net.ipv4.ip_forward=1" > /etc/sysctl.d/99-forward.conf
sysctl --system

# NAT
cp nftables.conf /etc/nftables.conf
systemctl enable nftables
systemctl restart nftables

# DHCP so na LAN
cp ../dhcp/dhcpd.conf /etc/dhcp/dhcpd.conf
sed -i 's/^INTERFACESv4=.*/INTERFACESv4="enp0s8"/' /etc/default/isc-dhcp-server
systemctl enable isc-dhcp-server
systemctl restart isc-dhcp-server

# conferir
ip a
nft list ruleset
systemctl status isc-dhcp-server --no-pager
