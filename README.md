# Cardeal Ltda - cardeal.local

Trabalho de Redes de Computadores (UFPel): rede local da Cardeal Ltda montada
no VirtualBox com 4 VMs Debian 13.

| VM | Nome | IP | Serviços |
|---|---|---|---|
| VM1 | gw | 192.168.10.1 (LAN) + NAT do VirtualBox (WAN) | NAT, DHCP |
| VM2 | ns-web | 192.168.10.10 | DNS (bind9), Web (apache) |
| VM3 | mail | 192.168.10.20 | E-mail (postfix, dovecot), arquivos (samba) |
| VM4 | cliente | DHCP (192.168.10.100 a .200) | Firefox, Thunderbird, Wireshark |

## Pastas
- `topologia/` - desenho da rede
- `gateway/`, `dhcp/` - VM1
- `dns/`, `web/` - VM2
- `email/`, `smb/` - VM3
- `cliente/` - VM4
- `wireshark/` - capturas (dhcp, dns, http, email)
- `prints/` - telas do navegador e do wireshark
- `relatorio/` - relatório

## Como montar
No VirtualBox:
- VM1 com duas placas: placa 1 em NAT, placa 2 em Rede Interna `cardeal`
- VM2, VM3 e VM4 com uma placa em Rede Interna `cardeal`
- 1 GB de RAM nos servidores, 2 GB no cliente

Instalar o Debian 13 (netinst) em cada uma. Nos servidores, marcar só
"servidor SSH" e "utilitários padrão"; no cliente, também o desktop Xfce.

A ordem importa: primeiro o gateway, porque as outras VMs só têm internet
através dele. Os scripts rodam como root (`su -`) de dentro da pasta deles.
Para passar a pasta para as VMs, rodei `python3 -m http.server` no notebook e
baixei com `wget` na VM (o notebook é `10.0.2.2` pela NAT da VM1).

1. VM1: `cd gateway && bash setup-gateway.sh`
2. VM2: `cd dns && bash setup-dns-web.sh` (no console da VM, porque o IP muda no final)
3. VM3: `cd email && bash setup-mail-smb.sh` (idem)
4. VM4: `cd cliente && bash setup-cliente.sh`, depois sair e entrar de novo na sessão

Usuários: `pamela`, `joao` e `maria`, senha `cardeal123`.

## Testes (na VM4)
```bash
ip a                                  # IP entre .100 e .200
ping 192.168.10.1                     # gateway
ping 8.8.8.8                          # internet pelo NAT
dig www.cardeal.local                 # 192.168.10.10
dig MX cardeal.local                  # mail.cardeal.local
curl -I http://www.cardeal.local      # 200 OK
smbclient //arquivos.cardeal.local/producao -U pamela -c ls
swaks --to maria@cardeal.local --from pamela@cardeal.local --server mail.cardeal.local
```
Thunderbird: conta `pamela@cardeal.local`, IMAP `mail.cardeal.local` porta 143,
SMTP `mail.cardeal.local` porta 25, sem SSL.
