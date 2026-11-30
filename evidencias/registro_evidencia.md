# Registro de evidencia

> Índice único de la evidencia del proyecto. Cada archivo de `evidencias/` tiene una fila con
> lo que demuestra, el ejercicio al que pertenece y su hash. El informe cita el identificador
> (por ejemplo E1-03), no el nombre del archivo.

## Convención

- Formato: `E{ejercicio}-{nº}-{descripcion-corta}.png`
  Ejemplos: `E1-04-handshake-capturado.png`, `E2-03-http-credenciales.png`, `E3-01-sqli-login.png`.
- Carpetas: `evidencias/ej1/`, `ej2/`, `ej3/`, `ej4/`.
- Toda captura debe incluir **el comando y su salida** en la misma imagen, o el contexto suficiente
  para que un tercero entienda qué se está viendo.
- Los archivos de texto (salidas de hashcat, logs) van con el mismo ID y extensión `.txt`.
- Registrar el hash inmediatamente después de guardar:

```bash
sha256sum evidencias/ej1/E1-04-handshake-capturado.png
```

## Índice

### Ejercicio 1 — Red inalámbrica

| ID | Archivo | Qué demuestra | Estado |
|---|---|---|---|
| E1-01 | `ej1/E1-01-radios-hwsim.png` | Cuatro radios virtuales con nombres y MAC unicas | guardada |
| E1-02 | `ej1/E1-02-hostapd-ap-enabled.png` | AP levantado (`AP-ENABLED`) con SSID `lab-wifi` | guardada |
| E1-03 | `ej1/E1-03-cliente-asociado.png` | Cliente asociado a `lab-wifi` | guardada |
| E1-04 | `ej1/E1-04-handshake-capturado.png` | `airodump-ng` mostrando `WPA handshake` | guardada |
| E1-05 | `ej1/E1-05-handshake-verificado.png` | `aircrack-ng` confirmando 1 handshake | guardada |
| E1-06 | `ej1/E1-06-aircrack-key-found.png` | Clave crackeada con aircrack, 12.573 k/s | guardada |
| E1-07 | `ej1/E1-07-hashcat-tasas.png` | `Status: Cracked` y 10.572 H/s | guardada |
| E1-08 | `ej1/E1-08-wep-ivs.png` | Captura WEP con IVs y crackeo | pendiente |
| E1-09b | `ej1/E1-09b-sae-sin-hashes.png` | SAE sin material crackeable (`no hashes written`) | guardada |
| E1-10a | `ej1/E1-10a-transicion-cliente-conectado.png` | Cliente WPA2 conectado al AP en modo transicion | guardada |
| E1-10b | `ej1/E1-10b-transicion-crackeada.png` | Downgrade: handshake WPA2 crackeado (10.743 H/s) | guardada |
| E1-11 | `ej1/E1-11-ap-isolate.png` | Dos clientes en el AP endurecido y 100% packet loss entre ellos | guardada |
| E1-12 | `ej1/E1-12-pmf-deauth-bloqueado.png` | Deauth sin efecto con PMF obligatorio | guardada |
| E1-13 | `ej1/E1-13-passphrase-fuerte.png` | Diccionario agotado (`Exhausted`) con clave fuerte | guardada |
| E1-14 | `ej1/E1-14-tabla-tiempos.txt` | Tiempo proyectado por espacio de claves (salida del script 04) | guardada |

### Ejercicio 2 — MITM y TLS

| ID | Archivo | Qué demuestra | Estado |
|---|---|---|---|
| E2-01 | `ej2/E2-01-arp-envenenado.png` | Tabla ARP de la víctima apuntando al atacante | guardada |
| E2-02 | `ej2/E2-02-arpspoof-activo.png` | `arpspoof` enviando ARP falsos en ambos sentidos | guardada |
| E2-03 | `ej2/E2-03-http-credenciales.png` | Credenciales en claro (`username=...&password=...`) | guardada |
| E2-04 | `ej2/E2-04-https-ilegible.png` | TLS: solo handshake y Application Data, sin contenido | guardada |
| E2-05 | `ej2/E2-05-certificado-rechazado.png` | `verify error: self-signed certificate` | guardada |
| E2-06 | `ej2/E2-06-hsts-header.png` | Header HSTS con `max-age=300` | guardada |
| E2-07 | `ej2/E2-07-sslstrip-fallido.png` | Intento de downgrade bloqueado por HSTS | pendiente |
| E2-08 | `ej2/E2-08-tls-handshake-openssl.png` | TLS 1.3 con AES-256-GCM y firma RSA-PSS | guardada |
| E2-09a | `ej2/E2-09a-dnsspoof-activo.png` | ARP + dnsspoof + servidor falso y consultas de la víctima | guardada |
| E2-09b | `ej2/E2-09b-dns-victima-sitio-falso.png` | La víctima resuelve intranet.lab a la IP del atacante y recibe el sitio falso | guardada |

### Ejercicio 3 — SSDLC/DVWA

| ID | Archivo | Qué demuestra | Estado |
|---|---|---|---|
| E3-01 | `ej3/E3-01-poc-5-vulnerabilidades.png` | Los 5 PoC: SQLi con hashes, XSS-R, XSS-S, command injection y IDOR | guardada |
| E3-02 | `ej3/E3-02-sqli-fix.png` | Mismo ataque tras el parche | pendiente |
| E3-03 | `ej3/E3-03-xss-reflejado-poc.png` | XSS reflejado | en E3-01 |
| E3-04 | `ej3/E3-04-xss-almacenado-poc.png` | XSS almacenado | en E3-01 |
| E3-05 | `ej3/E3-05-command-injection-poc.png` | Command injection | en E3-01 |
| E3-06 | `ej3/E3-06-idor-poc.png` | IDOR | en E3-01 |
| E3-07 | `ej3/E3-07-md5-hashes.png` | Contraseñas en MD5 en la base | pendiente |
| E3-08 | `ej3/E3-08-verificacion-post-fix.png` | Re-test: 0 hashes, 0 scripts, IP rechazada, access denied | guardada |

### Ejercicio 4 — Informe

| ID | Archivo | Qué demuestra | Estado |
|---|---|---|---|
| E4-01 | `ej4/E4-01-portada.png` | Portada del informe | pendiente |
| E4-02 | `ej4/E4-02-tabla-hallazgos.png` | Tabla con CVSS y ATT&CK | pendiente |

## Logs

| Archivo | Contenido |
|---|---|
| `01-wifi/logs/hostapd-wpa2.log` | AP-ENABLED, AP-STA-CONNECTED y EAPOL-4WAY-HS-COMPLETED del AP de laboratorio |

## Archivos tecnicos (no imagen)

| ID | Archivo | Que demuestra |
|---|---|---|
| E2-CAP1 | `02-mitm/capturas/http-credenciales.pcap` | POST HTTP con credenciales en claro |
| E2-CAP2 | `02-mitm/capturas/tls-ilegible.pcap` | Mismo trafico por TLS 1.3, sin contenido legible |

| ID | Archivo | Que demuestra |
|---|---|---|
| E1-CAP1 | `01-wifi/capturas/wpa2-handshake.pcap` | Handshake de 4 vias completo del AP `lab-wifi` |

## Registro de hashes

| ID | SHA-256 |
|---|---|
| | |
