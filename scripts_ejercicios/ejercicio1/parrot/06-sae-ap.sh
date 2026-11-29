#!/usr/bin/env bash
# =============================================================================
# 06 - AP en WPA3-SAE y modo transicion (downgrade)
# MAQUINA : parrot
# USO     : ./06-sae-ap.sh            -> WPA3-SAE puro
#           ./06-sae-ap.sh transition -> WPA3+WPA2 (acepta clientes sin SAE)
# RESULT  : cliente conectado; en SAE no hay material crackeable, en transicion SI
# =============================================================================
set -uo pipefail
export PATH="$PATH:/usr/sbin:/sbin"
MODO="${1:-sae}"

if [ "$MODO" = "transition" ]; then
    APCONF=/home/user/lab/hostapd-transition.conf
    STACONF=/home/user/lab/sta-trans.conf
    LOG=/tmp/hostapd-trans.log
    echo "Modo TRANSICION: el AP acepta WPA2, y ese handshake si es atacable"
else
    APCONF=/home/user/lab/hostapd-sae.conf
    STACONF=/home/user/lab/sta-sae.conf
    LOG=/tmp/hostapd-sae.log
    echo "Modo SAE: sin ataque offline posible"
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

echo "--- cliente:"; iw dev sta0 link | head -3
echo "--- AP:"; sudo grep -E "AP-ENABLED|AP-STA-CONNECTED|SAE|4WAY" "$LOG" | tail -4
