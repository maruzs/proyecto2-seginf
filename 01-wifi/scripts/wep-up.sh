#!/usr/bin/env bash
# Levanta el AP en WEP y conecta el cliente. Uso: bash ~/lab/wep-up.sh
set -uo pipefail
export PATH="$PATH:/usr/sbin:/sbin"

sudo systemctl stop wpa_supplicant 2>/dev/null || true
sudo pkill -x wpa_supplicant 2>/dev/null || true
sudo pkill hostapd 2>/dev/null || true
sleep 1

sudo ip link set ap0 down 2>/dev/null || true
sudo ip link set sta0 down 2>/dev/null || true
sleep 1

sudo hostapd -B -f /tmp/hostapd-wep.log /home/user/lab/hostapd-wep.conf
sleep 2
sudo ip link set sta0 up
sudo wpa_supplicant -i sta0 -c /home/user/lab/sta-wep.conf -B
sleep 5

echo "--- cliente:"
iw dev sta0 link | head -3
echo "--- AP:"
sudo grep -E "AP-ENABLED|AP-STA-CONNECTED" /tmp/hostapd-wep.log | tail -3
