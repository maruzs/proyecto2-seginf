#!/usr/bin/env bash
# =============================================================================
# 07 - AP endurecido con dos clientes
# MAQUINA : parrot
# ORDEN   : despues de mostrar que WPA2 cae; aqui se aplican las contramedidas
# RESULT  : lab-wifi-hard con SAE, PMF obligatorio, ap_isolate y WPS apagado
# =============================================================================
set -uo pipefail
export PATH="$PATH:/usr/sbin:/sbin"

sudo systemctl stop wpa_supplicant 2>/dev/null || true
sudo pkill -x wpa_supplicant 2>/dev/null || true
sudo pkill hostapd 2>/dev/null || true
sleep 1
sudo ip link set ap0 down 2>/dev/null || true
sudo ip link set sta0 down 2>/dev/null || true
sudo ip link set sta1 down 2>/dev/null || true
sleep 1

sudo hostapd -B -f /tmp/hostapd-hard.log /home/user/lab/hostapd-hardened.conf
sleep 2

# El monitor debe quedar en el canal del AP endurecido (1).
# Ese fue el bug que dejo aireplay "Waiting for beacon frame" para siempre.
sudo iw dev mon0 set channel 1 2>/dev/null || true

# Dos clientes para poder demostrar ap_isolate
sudo ip link set sta0 up
sudo wpa_supplicant -i sta0 -c /home/user/lab/sta-hard.conf -B
sudo ip link set sta1 up
sudo wpa_supplicant -i sta1 -c /home/user/lab/sta-hard.conf -B
sleep 7

# IPs del mismo segmento: sin aislamiento se verian, con aislamiento no
sudo ip addr add 192.168.70.2/24 dev sta0 2>/dev/null || true
sudo ip addr add 192.168.70.3/24 dev sta1 2>/dev/null || true

echo "--- sta0:"; iw dev sta0 link | head -2
echo "--- sta1:"; iw dev sta1 link | head -2
echo "--- MACs:"; cat /sys/class/net/sta0/address /sys/class/net/sta1/address
sudo grep -E "AP-ENABLED|AP-STA-CONNECTED|4WAY" /tmp/hostapd-hard.log | tail -4
