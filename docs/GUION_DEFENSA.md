# Guion de defensa (online, pantalla compartida)

Objetivo: demostrar en 15–18 minutos que el trabajo se hizo, que se entiende y que
las decisiones están justificadas. Todo lo que se muestra está en el repo o se
ejecuta en vivo sobre las VMs.

## Antes de conectarse (checklist de 10 minutos)

- [ ] Las tres VMs arriba: `VBoxManage list runningvms` debe listar las tres.
- [ ] `ssh gw 'systemctl is-active apache2'` → `active`.
- [ ] `ssh parrot 'bash ~/lab/wifi-up.sh'` (por si Parrot se reinició).
- [ ] Terminal 1 abierta en `~/Desktop/Uni-2026-2/Seguridad_Informatica/Proyecto2SegInf/lab`.
- [ ] Pestañas abiertas: `04-informe/informe.pdf`, el repo en GitHub, `evidencias/ej1`.
- [ ] Tamaño de fuente del terminal a 14–16 pt (se ve en la grabación).
- [ ] Notificaciones del sistema silenciadas.
- [ ] Plan B listo: las capturas ya están en `evidencias/`, no dependen de la red.

## Estructura (18 min)

| Min | Bloques | Qué se muestra |
|---|---|---|
| 0–2 | Arquitectura | `RED.md`, diagrama, por qué red interna |
| 2–7 | Ej.1 | handshake, crackeo, SAE, transición, PMF |
| 7–12 | Ej.2 | ARP spoof, credenciales, TLS, HSTS, certificado |
| 12–16 | Ej.3 | PoC que ya no funciona, `git log`, diff |
| 16–18 | Informe | CVSS, ATT&CK, pendientes declarados |

---

## 0–2 min · Arquitectura

**Muestra:** `sed -n '1,30p' RED.md`

**Di:** tres VMs en una red interna de VirtualBox, sin salida a la LAN real. La red
interna es una decisión de alcance: con «adaptador puente» el ARP spoofing habría
tocado la red doméstica, que está fuera del alcance. El ataque inalámbrico ocurre sobre
un AP propio levantado con hostapd sobre radios virtuales (`mac80211_hwsim`), que el
enunciado permite («o su propio SO»).

## 2–7 min · Ejercicio 1

```bash
# 1. handshake ya capturado (determinista, no depende de RF)
ssh parrot 'aircrack-ng /home/user/lab/cap-01.cap | tail -4'

# 2. clave recuperada y tasa
ssh parrot 'hashcat -m 22000 /home/user/lab/hs.22000 /home/user/lab/wl.txt --show | tail -1'
ssh parrot 'hashcat -b -m 22000 | grep Speed'

# 3. tabla de tiempos
bash scripts_ejercicios/ejercicio1/parrot/04-diccionario-y-tiempos.sh
```

**Di:** el handshake se capturó tras un deauth controlado. El ataque es **offline**
porque el handshake contiene el MIC, que se puede verificar sin tocar el AP: PMK =
PBKDF2(contraseña, SSID, 4096), y de ahí PTK. Por eso 200.000 candidatas tardan 7 s y
pasar de 6 a 8 caracteres multiplica el tiempo por 676.

**Muestra:** `evidencias/ej1/E1-09b` (SAE sin hashes), `E1-10b` (transición crackeada),
`E1-12` (deauth sin efecto con PMF).

**Di:** SAE deriva una clave distinta por intento, así que no hay diccionario posible.
Pero activar SAE y seguir aceptando WPA2 en modo transición devuelve la debilidad: eso
es un downgrade y es el hallazgo H-04.

## 7–12 min · Ejercicio 2

```bash
# 1. derivar la víctima al gateway y envenenar ARP
ssh victim 'bash ~/lab/01-enrutar-por-gateway.sh'
ssh parrot 'sudo ip neigh | head -3'
ssh parrot 'sudo arpspoof -i enp0s8 -t 10.10.10.20 -r 10.10.10.1'   # Ctrl+C al final

# en otra terminal, mientras corre:
ssh victim 'ip neigh | grep 10.10.10.1'    # debe mostrar la MAC del atacante

# 2. lo capturado, ya en archivo
ssh parrot 'tshark -r /home/user/lab/mitm-http.pcap -Y "http.request.method==POST" -T fields -e http.file_data | xxd -r -p'
ssh parrot 'tshark -r /home/user/lab/mitm-tls.pcap -Y "tls" -T fields -e tls.record.content_type | sort | uniq -c'
ssh parrot 'openssl s_client -connect 10.10.10.1:443 -tls1_3 </dev/null 2>/dev/null | grep -E "Protocol|Cipher|Peer signature"'
```

**Di:** `ip_forward=1` es lo que hace el ataque silencioso: el atacante reenvía. El
`.pcap` de HTTP muestra `username=...&password=...`; el de HTTPS solo tipos de registro
(22 handshake, 23 application data). El handshake es TLS 1.3 con AES-256-GCM y firma
RSA-PSS. El `.pcap` seguirá ilegible aunque mañana se obtenga la clave privada, por
ECDHE: eso es forward secrecy.

**Muestra:** `evidencias/ej2/E2-05` (certificado rechazado) y `E2-06` (HSTS).

## 12–16 min · Ejercicio 3

```bash
git log --oneline | head -8
git show --stat 989894f
git show 989894f | head -30          # diff de la SQLi
ssh gw 'bash ~/lab/verify.sh'        # los ataques ya no funcionan
```

**Di:** cada corrección es un commit, no un parche único. La SQLi no se arregló
filtrando comillas: se separó el código del dato con `mysqli_prepare`, así el motor
nunca interpreta el valor como SQL. XSS se corrigió escapando en la salida, no borrando
en la entrada. El IDOR se corrigió con una comprobación de rol en el servidor.

## 16–18 min · Informe

**Muestra:** `informe.pdf`, páginas de tabla de hallazgos y ATT&CK.

**Di:** 9 hallazgos con CVSS 3.1 y mapeo ATT&CK; cinco corregidos y verificados, dos
mitigados y dos declarados como pendientes (MD5 y 802.1X). Declarar lo pendiente es
parte del trabajo: un informe que dice que todo está resuelto no es creíble.

---

## Cambios en vivo (los pide la pauta)

**A. «Cambia el hardening»** — 90 segundos:

```bash
ssh parrot
sudo sed -i 's/^ap_isolate=1/ap_isolate=0/' ~/lab/hostapd-hardened.conf
bash ~/lab/harden-up.sh
ping -c3 -W1 -I sta0 192.168.70.3      # ahora responde: sin aislamiento se ven
```

**B. «Quita un parche»** — sin desplegar, con el diff:

```bash
git log --oneline -- 03-web/app/vulnerabilities/xss_r/source/low.php
git show 8db4f67
```

Explica qué línea cambió y qué volvería a pasar. Si te piden desplegarlo, `git revert
8db4f67`, `scp` del archivo y `systemctl reload apache2`.

## Plan B

Si algo no responde: no lo arregles en vivo más de 30 segundos. Cambia a las capturas de
`evidencias/` y di «esto ya está documentado, sigo con la siguiente». La defensa se
evalúa por lo que sabes, no por la latencia de la VM.

## Honestidad declarada (dilo tú antes de que lo pregunten)

- WEP: el AP se configuró y levantó, pero las radios virtuales no dieron diversidad de
  IVs (60 de 5.000) y el ataque PTW no se completó. Es limitación del entorno.
- MD5 sigue pendiente: migrar requiere rehash al login y se declaró como trabajo futuro.
- No hubo video, por decisión del estudiante.

## Diez respuestas de bolsillo

1. **¿Por qué offline?** El handshake da material verificable (MIC) sin interactuar con el AP.
2. **¿Por qué SAE resiste?** Clave distinta por intento: no hay nada que comparar offline.
3. **¿Qué es PMF?** 802.11w: autentica las tramas de gestión, así el deauth falsificado se descarta.
4. **¿Qué rompe `ap_isolate`?** El ARP spoofing: sin reenvío unicast entre clientes no hay MITM.
5. **¿Por qué el pcap TLS no se descifra?** Claves efímeras (ECDHE) + AEAD.
6. **¿Límite de HSTS?** El primer acceso, antes de haber recibido el header.
7. **Hash vs cifrado** Hash no se revierte y no lleva clave; el cifrado sí.
8. **¿Por qué `escapeshellarg`?** Neutraliza metacaracteres aunque la validación falle.
9. **¿Por qué consulta parametrizada?** Separa código de datos; el filtrado por comillas es evadible.
10. **¿Cómo se corrige IDOR?** Comprobando en el servidor que el recurso pertenece al usuario o que es admin.
