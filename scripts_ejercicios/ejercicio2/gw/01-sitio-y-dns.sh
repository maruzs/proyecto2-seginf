#!/usr/bin/env bash
# =============================================================================
# 01 - Sitio HTTP/HTTPS con HSTS y DNS del laboratorio
# MAQUINA : gw (lab-gw)
# ORDEN   : primero del Ej.2. Prepara el escenario antes de atacar.
# RESULT  : http://intranet.lab y https://intranet.lab responden;
#           dnsmasq resuelve intranet.lab -> 10.10.10.1
# =============================================================================
set -uo pipefail
export PATH="$PATH:/usr/sbin:/sbin"

# --- 1. Copiar el sitio ----------------------------------------------------
sudo mkdir -p /var/www/lab /etc/ssl/lab
sudo cp "$HOME/lab/site/"*.php /var/www/lab/
sudo chown -R www-data:www-data /var/www/lab

# --- 2. Certificado autofirmado -------------------------------------------
# openssl req -x509      genera un certificado autofirmado (no hay CA)
#   -newkey rsa:2048      clave RSA de 2048 bits
#   -nodes                sin passphrase (el servidor necesita leerla sin teclado)
#   -days 365             vigencia
#   -subj "/CN=..."       nombre comun
#   -addext subjectAltName  CRITICO: los clientes modernos validan SAN y ya
#                           no miran el CN. Sin SAN, el nombre nunca coincide.
sudo openssl req -x509 -newkey rsa:2048 -nodes -days 365 \
  -keyout /etc/ssl/lab/intranet.key -out /etc/ssl/lab/intranet.crt \
  -subj "/C=CL/ST=Maule/O=Laboratorio SegInf/CN=intranet.lab" \
  -addext "subjectAltName=DNS:intranet.lab,IP:10.10.10.1" 2>/dev/null
sudo chmod 600 /etc/ssl/lab/intranet.key

# --- 3. Apache -------------------------------------------------------------
# a2enmod ssl      habilita el modulo TLS
# a2enmod headers  habilita "Header always set", que es como se inyecta HSTS
sudo a2enmod ssl headers >/dev/null 2>&1 || true
sudo cp "$HOME/lab/apache-lab.conf" /etc/apache2/sites-available/lab.conf
sudo a2dissite 000-default >/dev/null 2>&1 || true
sudo a2ensite lab >/dev/null 2>&1
sudo apache2ctl configtest && sudo systemctl restart apache2

# --- 4. DNS ----------------------------------------------------------------
sudo cp "$HOME/lab/dnsmasq-lab.conf" /etc/dnsmasq.d/lab.conf
sudo systemctl restart dnsmasq 2>/dev/null || sudo systemctl start dnsmasq
sleep 1

echo "--- servicios (esperado: active active)"
systemctl is-active apache2 dnsmasq
echo "--- http (esperado 200)";  curl -s -o /dev/null -w "%{http_code}\n" http://127.0.0.1/
echo "--- https (esperado 200)"; curl -sk -o /dev/null -w "%{http_code}\n" https://127.0.0.1/
echo "--- HSTS (esperado max-age=300)"
curl -sk -D - -o /dev/null https://127.0.0.1/ | grep -i strict-transport
echo "--- DNS (esperado 10.10.10.1)"; getent hosts intranet.lab
