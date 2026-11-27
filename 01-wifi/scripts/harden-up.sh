#!/usr/bin/env bash
# AP endurecido + dos clientes. Uso: bash ~/lab/harden-up.sh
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
sleep 1
# el monitor debe estar en el mismo canal que el AP
sudo iw dev mon0 set channel 1 2>/dev/null || true
sleep 2

sudo ip link set sta0 up
sudo wpa_supplicant -i sta0 -c /home/user/lab/sta-hard.conf -B
sudo ip link set sta1 up
sudo wpa_supplicant -i sta1 -c /home/user/lab/sta-hard.conf -B
sleep 7

sudo ip addr add 192.168.70.2/24 dev sta0 2>/dev/null || true
sudo ip addr add 192.168.70.3/24 dev sta1 2>/dev/null || true

echo "--- sta0:"; iw dev sta0 link | head -3
echo "--- sta1:"; iw dev sta1 link | head -3
echo "--- MACs:"; cat /sys/class/net/sta0/address /sys/class/net/sta1/address
echo "--- log:"; sudo grep -E "AP-ENABLED|AP-STA-CONNECTED|4WAY" /tmp/hostapd-hard.log | tail -4
