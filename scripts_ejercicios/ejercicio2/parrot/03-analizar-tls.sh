#!/usr/bin/env bash
# =============================================================================
# 06 - Comprobar que HTTPS no se puede leer (y por que)
# MAQUINA : parrot
# ORDEN   : despues de capturar el POST por HTTPS
# RESULT  : solo tipos de registro TLS (22 handshake, 23 application data)
# =============================================================================
set -uo pipefail
export PATH="$PATH:/usr/sbin:/sbin"

# Captura del trafico cifrado
sudo timeout 25 tcpdump -i enp0s8 -s0 -w /home/user/lab/mitm-tls.pcap "tcp port 443" >/dev/null 2>&1 &
sleep 2
echo "Capturando 25 s. Ejecuta el POST por HTTPS en la victima."
sleep 26

# tls.record.content_type: 20 change_cipher_spec, 22 handshake, 23 app data.
# Si solo aparecen estos numeros y ningun texto, el cifrado cumple su funcion.
echo "=== tipos de registro TLS observados ==="
sudo tshark -r /home/user/lab/mitm-tls.pcap -Y "tls" -T fields -e tls.record.content_type | sort | uniq -c

echo "=== handshake observado: version, suite y firma ==="
openssl s_client -connect 10.10.10.1:443 -tls1_3 </dev/null 2>/dev/null \
  | grep -E "Protocol|Cipher|Peer signature|Server Temp Key"

echo "=== certificado rechazado por no tener CA de confianza ==="
openssl s_client -connect 10.10.10.1:443 -verify_return_error </dev/null 2>&1 \
  | grep -iE "verify error|self-signed" | head -2
