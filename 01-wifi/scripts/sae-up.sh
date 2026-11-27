#!/usr/bin/env bash
# Levanta el AP en WPA3-SAE y conecta el cliente. Uso: bash ~/lab/sae-up.sh [sae|transition]
set -uo pipefail
export PATH="$PATH:/usr/sbin:/sbin"
MODE="${1:-sae}"

if [ "$MODE" = "transition" ]; then
    APCONF=/home/user/lab/hostapd-transition.conf
    STACONF=/home/user/lab/sta-trans.conf
    LOG=/tmp/hostapd-trans.log
else
    APCONF=/home/user/lab/hostapd-sae.conf
    STACONF=/home/user/lab/sta-sae.conf
    LOG=/tmp/hostapd-sae.log
fi

sudo systemctl stop wpa_supplicant 2>/dev/null || true
sudo pkill -x wpa_supplicant 2>/dev/null || true
sudo pkill hostapd 2>/dev/null || true
sleep 1
sudo ip link set ap0 down 2>/dev/null || true
sudo ip link set sta0 down 2>/dev/null || true
sleep 1

sudo hostapd -B -f "$LOG" "$APCONF"
sleep 2
sudo ip link set sta0 up
sudo wpa_supplicant -i sta0 -c "$STACONF" -B
sleep 6

echo "--- cliente:"
iw dev sta0 link | head -3
echo "--- AP:"
sudo grep -E "AP-ENABLED|AP-STA-CONNECTED|SAE|4WAY" "$LOG" | tail -4
