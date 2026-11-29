#!/usr/bin/env bash
# =============================================================================
# 05 - AP en WEP (comparacion de protocolos)
# MAQUINA : parrot
# ORDEN   : despues del bloque WPA2 (05 y 06 son excluyentes con 02)
# RESULT  : AP "lab-wifi-wep" arriba y cliente conectado
# NOTA    : el AP levanta, pero la reinyeccion con radios virtuales no produjo
#           diversidad de IVs (60 de 5.000); se documenta como limitacion.
# =============================================================================
set -uo pipefail
export PATH="$PATH:/usr/sbin:/sbin"

sudo systemctl stop wpa_supplicant 2>/dev/null || true
sudo pkill -x wpa_supplicant 2>/dev/null || true
sudo pkill hostapd 2>/dev/null || true
sleep 1
sudo ip link set ap0 down 2>/dev/null || true
sudo ip link set sta0 down 2>/dev/null || true
sleep 1

# Config WEP: clave de 104 bits = 13 caracteres ASCII, entre comillas.
# Sin comillas hostapd interpreta el valor como hexadecimal y falla.
sudo hostapd -B -f /tmp/hostapd-wep.log /home/user/lab/hostapd-wep.conf
sleep 2
sudo ip link set sta0 up
sudo wpa_supplicant -i sta0 -c /home/user/lab/sta-wep.conf -B
sleep 6

echo "--- esperado: Connected ... SSID: lab-wifi-wep"
iw dev sta0 link | head -3
sudo grep -E "AP-ENABLED|AP-STA-CONNECTED" /tmp/hostapd-wep.log | tail -2
