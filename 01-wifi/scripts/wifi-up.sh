#!/usr/bin/env bash
# Levanta el entorno WiFi del laboratorio dentro de Parrot.
# Uso:  bash ~/lab/wifi-up.sh
# Es idempotente: si las radios ya están renombradas, no hace nada.
set -uo pipefail
export PATH="$PATH:/usr/sbin:/sbin"

echo "[1/4] radios virtuales"
if lsmod | grep -q mac80211_hwsim; then
    echo "      ya cargado, se omite modprobe"
else
    sudo modprobe mac80211_hwsim radios=4
    sleep 1
fi

echo "[2/4] renombrando interfaces"
for pair in wlan0:ap0 wlan1:sta0 wlan2:mon0 wlan3:sta1; do
    old="${pair%%:*}"; new="${pair##*:}"
    if [ -e "/sys/class/net/$old" ]; then
        sudo nmcli device set "$old" managed no 2>/dev/null || true
        sudo ip link set "$old" down || true
        sudo ip link set "$old" name "$new"
        echo "      $old -> $new"
    fi
done

echo "[3/4] modo monitor"
if [ -e /sys/class/net/mon0 ]; then
    sudo ip link set mon0 down
    sudo iw dev mon0 set type monitor
    sudo ip link set mon0 up
fi

echo "[4/4] IP del segmento de laboratorio"
sudo nmcli con up lab-intnet 2>/dev/null || \
    sudo nmcli con add type ethernet ifname enp0s8 con-name lab-intnet \
        ipv4.method manual ipv4.addresses 10.10.10.10/24 \
        ipv4.never-default yes connection.autoconnect yes
    sudo nmcli con up lab-intnet

# Reafirmar monitor: NetworkManager u otro proceso puede haberlo bajado
sudo ip link set mon0 down 2>/dev/null || true
sudo iw dev mon0 set type monitor
sudo ip link set mon0 up

echo
echo "Estado:"
iw dev | grep -E "phy#|Interface|type"
ip -br a | grep -E "enp0s8|ap0|sta0|mon0|sta1"
echo
echo "Siguiente paso: sudo hostapd -dd ~/lab/hostapd-wpa2.conf"
