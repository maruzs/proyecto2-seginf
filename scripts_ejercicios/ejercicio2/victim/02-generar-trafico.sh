#!/usr/bin/env bash
# =============================================================================
# 03 - Generar trafico con credenciales (HTTP y HTTPS)
# MAQUINA : victim
# ORDEN   : durante la captura del atacante
# RESULT  : un POST /login.php con usuario y contrasena por cada protocolo
# =============================================================================
# Se usa python3 y no curl porque la victima no tiene curl instalado y porque
# urllib escribe un POST real, igual que un formulario del navegador.
# Las credenciales son de prueba: no son secretos reales.
set -uo pipefail

echo "=== HTTP (texto plano: las credenciales se pueden leer) ==="
python3 -c "import urllib.parse,urllib.request; d=urllib.parse.urlencode({'username':'vboxuser','password':'ClaveDePrueba123'}).encode(); print(urllib.request.urlopen('http://intranet.lab/login.php', d).status)"

echo "=== HTTPS (mismo POST, cifrado: no se puede leer) ==="
# _create_unverified_context evita que el script falle por el certificado
# autofirmado; en el navegador SI apareceria la advertencia.
python3 -c "import ssl,urllib.parse,urllib.request; ctx=ssl._create_unverified_context(); d=urllib.parse.urlencode({'username':'vboxuser','password':'ClaveDePrueba123'}).encode(); print(urllib.request.urlopen('https://intranet.lab/login.php', d, context=ctx).status)"
