#!/usr/bin/env bash
# =============================================================================
# 02 - Verificar que los cinco parches cierran la causa raiz
# MAQUINA : gw
# ORDEN   : despues de desplegar la version parcheada (HEAD del repo)
# RESULT  : 0 hashes, 0 scripts, IP rechazada y Access denied
# =============================================================================
# La idea no es "el payload ya no funciona" sino "la causa desaparecio".
# Por eso se cuenta cuantos hashes salen (no si sale el mismo string) y se
# prueba el mismo endpoint con un usuario sin privilegios.
set -uo pipefail
BASE=http://127.0.0.1/dvwa

login() {
    local user="$1" pass="$2" jar="$3" token
    rm -f "$jar"
    curl -s -c "$jar" "$BASE/login.php" -o /tmp/lp.html
    token=$(grep -oP "name=.user_token. value=.\K[a-f0-9]+" /tmp/lp.html | head -1)
    curl -s -b "$jar" -c "$jar" -X POST \
        -d "username=$user&password=$pass&Login=Login&user_token=$token" \
        -o /dev/null "$BASE/login.php"
}
login admin password /tmp/c
login gordonb abc123 /tmp/g

echo "=== 1. SQL Injection ==="
H=$(curl -s -b /tmp/c "$BASE/vulnerabilities/sqli/?id=1%27%20UNION%20SELECT%20user,password%20FROM%20users%23&Submit=Submit" | grep -oE "[a-f0-9]{32}" | wc -l)
echo "hashes MD5 expuestos: $H   (vulnerable: 4)"
echo
echo "=== 2. XSS reflejado (esperado: &lt;script&gt;) ==="
curl -s -b /tmp/c --get --data-urlencode "name=<script>alert(document.cookie)</script>" \
    "$BASE/vulnerabilities/xss_r/" | grep -o "<pre>.*</pre>"
echo
echo "=== 3. XSS almacenado ==="
curl -s -b /tmp/c -X POST --data-urlencode "txtName=<script>alert(1)</script>" \
    --data-urlencode "mtxMessage=hola2" --data-urlencode "btnSign=Sign Guestbook" \
    "$BASE/vulnerabilities/xss_s/" -o /dev/null
S=$(curl -s -b /tmp/c "$BASE/vulnerabilities/xss_s/" | grep -o "<script>alert(1)</script>" | wc -l)
echo "etiquetas <script> ejecutables: $S   (vulnerable: 1)"
echo
echo "=== 4. Command Injection (esperado: IP no valida) ==="
curl -s -b /tmp/c -X POST -d "ip=127.0.0.1;id&Submit=Submit" \
    "$BASE/vulnerabilities/exec/" | grep -oE "(Direccion IP no valida|uid=[^<]*)" | head -1
echo
echo "=== 5. IDOR (esperado: Access denied) ==="
curl -s -b /tmp/g "$BASE/vulnerabilities/authbypass/get_user_data.php"
echo
