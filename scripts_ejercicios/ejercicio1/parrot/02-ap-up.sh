#!/usr/bin/env bash
# =============================================================================
# 02 - Levantar el AP WPA2 y conectar el cliente
# MAQUINA : parrot
# ORDEN   : segundo. Requiere 01-wifi-up.sh.
# RESULT  : AP "lab-wifi" arriba y cliente asociado (4-way handshake hecho)
# =============================================================================
set -uo pipefail
export PATH="$PATH:/usr/sbin:/sbin"

# Por que se detiene el servicio: Debian/Parrot traen wpa_supplicant.service
# gestionado por D-Bus. Si queda vivo, compite por el ctrl_iface de la interfaz
# y la autenticacion falla con "Operation already in progress". Ese fue el bug
# que costo media hora en el laboratorio.
sudo systemctl stop wpa_supplicant 2>/dev/null || true
sudo pkill -x wpa_supplicant 2>/dev/null || true   # -x: solo el proceso exacto
sudo pkill hostapd 2>/dev/null || true
sleep 1

# Ciclo down/up: limpia el estado de asociacion previo en el driver.
# Sin esto, el cliente puede quedar "asociado" a una sesion vieja y no
# completar un handshake nuevo.
sudo ip link set ap0 down 2>/dev/null || true
sudo ip link set sta0 down 2>/dev/null || true
sleep 1

# hostapd:
#   -B  daemoniza (queda en segundo plano)
#   -f  escribe el log a archivo; ese log ES evidencia (AP-STA-CONNECTED)
sudo hostapd -B -f /tmp/hostapd-wpa2.log /home/user/lab/hostapd-wpa2.conf
sleep 2

# El cliente necesita la interfaz UP antes de que wpa_supplicant la use
sudo ip link set sta0 up
# wpa_supplicant: -i interfaz, -c config, -B background
sudo wpa_supplicant -i sta0 -c /home/user/lab/sta-wpa2.conf -B
sleep 6

echo "--- cliente (esperado: Connected to 02:00:00:00:00:00, SSID: lab-wifi)"
iw dev sta0 link | head -3
echo "--- AP (esperado: AP-STA-CONNECTED y 4WAY-HS-COMPLETED)"
sudo grep -E "AP-ENABLED|AP-STA-CONNECTED|4WAY-HS-COMPLETED" /tmp/hostapd-wpa2.log | tail -3
