#!/usr/bin/env bash
# Prepara el sitio HTTP/HTTPS y el DNS del laboratorio en lab-gw.
set -uo pipefail
export PATH="$PATH:/usr/sbin:/sbin"

# 1. sitio
sudo mkdir -p /var/www/lab /etc/ssl/lab
sudo cp /home/user/lab/site/*.php /var/www/lab/ 2>/dev/null || true
sudo chown -R www-data:www-data /var/www/lab

# 2. certificado propio (autofirmado) con SAN
sudo openssl req -x509 -newkey rsa:2048 -nodes -days 365 \
  -keyout /etc/ssl/lab/intranet.key -out /etc/ssl/lab/intranet.crt \
  -subj "/C=CL/ST=Maule/O=Laboratorio SegInf/CN=intranet.lab" \
  -addext "subjectAltName=DNS:intranet.lab,IP:10.10.10.1" 2>/dev/null
sudo chmod 600 /etc/ssl/lab/intranet.key

# 3. módulos y sitio
sudo a2enmod ssl headers >/dev/null 2>&1 || true
sudo cp /home/user/lab/apache-lab.conf /etc/apache2/sites-available/lab.conf
sudo a2dissite 000-default >/dev/null 2>&1 || true
sudo a2ensite lab >/dev/null 2>&1
sudo apache2ctl configtest && sudo systemctl restart apache2

# 4. DNS
sudo cp /home/user/lab/dnsmasq-lab.conf /etc/dnsmasq.d/lab.conf
sudo systemctl restart dnsmasq 2>/dev/null || sudo systemctl start dnsmasq
sleep 1

echo "--- servicios:"
systemctl is-active apache2 dnsmasq
echo "--- prueba local:"
curl -s -o /dev/null -w "http  -> %{http_code}\n" http://127.0.0.1/
curl -sk -o /dev/null -w "https -> %{http_code}\n" https://127.0.0.1/
curl -sk -D - -o /dev/null https://127.0.0.1/ | grep -i strict-transport || echo "(sin HSTS?)"
echo "--- DNS:"
dig +short intranet.lab @10.10.10.1 2>/dev/null || getent hosts intranet.lab
