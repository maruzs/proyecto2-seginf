#!/usr/bin/env bash
# =============================================================================
# 02 - Hacer que la victima salga por el gateway del laboratorio
# MAQUINA : victim (lab-victim)
# ORDEN   : segundo del Ej.2, antes de atacar.
# MOTIVO  : mientras la victima salga por su NAT, el atacante no puede estar
#           "en medio" de nada. Para el MITM su puerta de enlace debe ser
#           10.10.10.1, que es la maquina que vamos a suplantar.
# RESULT  : default via 10.10.10.1 y DNS 10.10.10.1
# =============================================================================
set -uo pipefail

# lab-intnet: NIC interna (enp0s8), IP 10.10.10.20.
# ipv4.gateway 10.10.10.1  -> ruta por defecto por el gateway del lab
# ipv4.dns 10.10.10.1      -> resuelve intranet.lab
# ipv4.route-metric 100    -> prioridad sobre el otro perfil
sudo nmcli connection modify lab-intnet \
    ipv4.gateway 10.10.10.1 ipv4.dns 10.10.10.1 ipv4.route-metric 100

# nat-lab: NIC NAT de VirtualBox. never-default evita DOS rutas por defecto
# (cuando hay dos, el trafico sale por la que no queremos y el MITM no ve nada).
# ignore-auto-dns: que no imponga los DNS del NAT.
sudo nmcli connection modify nat-lab ipv4.never-default yes ipv4.ignore-auto-dns yes

sudo nmcli connection up nat-lab >/dev/null 2>&1 || true
sudo nmcli connection up lab-intnet >/dev/null 2>&1 || true
sleep 2

echo "--- rutas (esperado: default via 10.10.10.1)"
ip r
echo "--- DNS (esperado: 10.10.10.1  intranet.lab)"
getent hosts intranet.lab
