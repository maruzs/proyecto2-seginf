#!/usr/bin/env bash
# =============================================================================
# 01 - Preparar las radios WiFi virtuales
# MAQUINA : parrot
# ORDEN   : primero de todos. Sin esto no existe AP ni cliente.
# PRERREQ : ninguno
# RESULT  : ap0, sta0, mon0 (monitor) y sta1, con IP 10.10.10.10 en enp0s8
# =============================================================================
# Por que existe este script: al reiniciar Parrot se pierden el modulo del kernel,
# los nombres de las interfaces y el modo monitor. El perfil de red SI persiste
# (NetworkManager lo guarda en disco), por eso al final solo se activa.
set -uo pipefail
export PATH="$PATH:/usr/sbin:/sbin"   # ssh no interactivo no incluye sbin en PATH

# --- 1. Cargar el modulo de radios virtuales --------------------------------
# mac80211_hwsim crea radios 802.11 en software. radios=4 porque necesitamos:
# una para el AP, dos para clientes (ap_isolate) y una para el monitor.
# -C equivale a preguntar "esta cargado?"; evita el error de cargarlo dos veces.
if lsmod | grep -q mac80211_hwsim; then
    echo "[1/4] modulo ya cargado"
else
    sudo modprobe mac80211_hwsim radios=4
    sleep 1
fi

# --- 2. Renombrar las interfaces -------------------------------------------
# NetworkManager intenta gestionar toda interfaz nueva y hostapd falla con
# "interface busy". managed no le quita el control.
# ip link set <antigua> name <nueva> EXIGE que la interfaz este DOWN:
# no se renombra una interfaz activa.
for pair in wlan0:ap0 wlan1:sta0 wlan2:mon0 wlan3:sta1; do
    old="${pair%%:*}"; new="${pair##*:}"
    if [ -e "/sys/class/net/$old" ]; then
        sudo nmcli device set "$old" managed no 2>/dev/null || true
        sudo ip link set "$old" down || true
        sudo ip link set "$old" name "$new"
        echo "      $old -> $new"
    fi
done

# --- 3. Modo monitor -------------------------------------------------------
# "set type monitor" cambia el modo de la radio: en vez de comportarse como
# cliente, entrega TODAS las tramas 802.11 del canal. Sin esto airodump no ve nada.
if [ -e /sys/class/net/mon0 ]; then
    sudo ip link set mon0 down
    sudo iw dev mon0 set type monitor
    sudo ip link set mon0 up
fi

# --- 4. IP del segmento de laboratorio -------------------------------------
# enp0s8 es la NIC de la red interna intnet-lab.
# 10.10.10.10/24 es el atacante. never-default: este segmento NO debe llevarse
# la ruta por defecto (Parrot sale a internet por su NAT, enp0s3).
sudo nmcli con up lab-intnet 2>/dev/null || {
    sudo nmcli con add type ethernet ifname enp0s8 con-name lab-intnet \
        ipv4.method manual ipv4.addresses 10.10.10.10/24 \
        ipv4.never-default yes connection.autoconnect yes
    sudo nmcli con up lab-intnet
}

# Reafirmar monitor: algun proceso puede haberlo bajado al activar la red.
sudo ip link set mon0 down 2>/dev/null || true
sudo iw dev mon0 set type monitor
sudo ip link set mon0 up

echo
echo "Estado esperado:"
echo "  ap0/sta0/sta1  type managed"
echo "  mon0           type monitor"
echo "  enp0s8         10.10.10.10/24"
iw dev | grep -E "phy#|Interface|type"
ip -br a | grep -E "enp0s8|ap0|sta0|mon0|sta1"
