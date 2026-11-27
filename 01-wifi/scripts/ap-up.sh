#!/usr/bin/env bash
# Levanta el AP WPA2 y conecta el cliente de laboratorio.
# Uso: bash ~/lab/ap-up.sh   (despues de wifi-up.sh)
set -uo pipefail
export PATH="$PATH:/usr/sbin:/sbin"

# El wpa_supplicant que arranca el sistema por D-Bus compite por la interfaz
# y provoca "Operation already in progress" al autenticar. Se detiene.
sudo systemctl stop wpa_supplicant 2>/dev/null || true
sudo pkill -x wpa_supplicant 2>/dev/null || true
sudo pkill hostapd 2>/dev/null || true
sleep 1

# Limpiar estado de asociacion previo
sudo ip link set ap0 down 2>/dev/null || true
sudo ip link set sta0 down 2>/dev/null || true
sleep 1

sudo hostapd -B -f /tmp/hostapd-wpa2.log /home/user/lab/hostapd-wpa2.conf
sleep 2
sudo ip link set sta0 up
sudo wpa_supplicant -i sta0 -c /home/user/lab/sta-wpa2.conf -B
sleep 5

echo "--- cliente:"
iw dev sta0 link | head -3
echo "--- AP:"
sudo grep -E "AP-ENABLED|AP-STA-CONNECTED|4WAY-HS-COMPLETED" /tmp/hostapd-wpa2.log | tail -3
