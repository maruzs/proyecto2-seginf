# Registro de evidencia

> Índice único de toda la evidencia del proyecto. Cada archivo de `evidencias/` debe tener
> una fila aquí: qué demuestra, en qué ejercicio se usa y su hash.
> En el informe se cita el ID (E1-03), no el nombre del archivo.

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
| E1-01 | `ej1/E1-01-radios-hwsim.png` | Cuatro radios virtuales cargadas (`phy#0..#3`) | pendiente |
| E1-02 | `ej1/E1-02-hostapd-ap-enabled.png` | AP levantado (`AP-ENABLED`) con SSID `lab-wifi` | pendiente |
| E1-03 | `ej1/E1-03-cliente-asociado.png` | Cliente asociado (`iw dev sta0 link`) | pendiente |
| E1-04 | `ej1/E1-04-handshake-capturado.png` | `airodump-ng` mostrando `WPA handshake` | pendiente |
| E1-05 | `ej1/E1-05-handshake-verificado.png` | `aircrack-ng` confirmando 1 handshake | pendiente |
| E1-06 | `ej1/E1-06-aircrack-key-found.png` | Clave crackeada con aircrack, 12.573 k/s | guardada |
| E1-07 | `ej1/E1-07-tabla-tiempos.png` | Tiempo y tasa según complejidad | pendiente |
| E1-08 | `ej1/E1-08-wep-ivs.png` | Captura WEP con IVs y crackeo | pendiente |
| E1-09b | `ej1/E1-09b-sae-sin-hashes.png` | SAE sin material crackeable (`no hashes written`) | guardada |
| E1-10a | `ej1/E1-10a-transicion-cliente-conectado.png` | Cliente WPA2 conectado al AP en modo transicion | guardada |
| E1-10b | `ej1/E1-10b-transicion-crackeada.png` | Downgrade: handshake WPA2 crackeado (10.743 H/s) | guardada |
| E1-10 | `ej1/E1-10-pmf-deauth-bloqueado.png` | Deauth sin efecto con PMF obligatorio | pendiente |
| E1-11 | `ej1/E1-11-ap-isolate.png` | Ping entre clientes fallando con `ap_isolate=1` | pendiente |
| E1-12 | `ej1/E1-12-pmf-deauth-bloqueado.png` | Deauth sin efecto con PMF obligatorio | guardada |
| E1-13 | `ej1/E1-13-passphrase-fuerte.png` | Diccionario agotado (`Exhausted`) con clave fuerte | guardada |

### Ejercicio 2 — MITM y TLS

| ID | Archivo | Qué demuestra | Estado |
|---|---|---|---|
| E2-01 | `ej2/E2-01-arp-envenenado.png` | Tabla ARP de la víctima apuntando al atacante | pendiente |
| E2-02 | `ej2/E2-02-bettercap-activo.png` | ARP spoofing en ejecución | pendiente |
| E2-03 | `ej2/E2-03-http-credenciales.png` | Credenciales en claro en Wireshark | pendiente |
| E2-04 | `ej2/E2-04-https-ilegible.png` | Mismo tráfico por HTTPS, sin poder leer | pendiente |
| E2-05 | `ej2/E2-05-certificado-rechazado.png` | Alerta de certificado en el navegador | pendiente |
| E2-06 | `ej2/E2-06-hsts-header.png` | `Strict-Transport-Security` en la respuesta | pendiente |
| E2-07 | `ej2/E2-07-sslstrip-fallido.png` | Intento de downgrade bloqueado por HSTS | pendiente |
| E2-08 | `ej2/E2-08-tls-handshake-openssl.png` | Suite, curva y firma del handshake TLS 1.3 | pendiente |

### Ejercicio 3 — SSDLC/DVWA

| ID | Archivo | Qué demuestra | Estado |
|---|---|---|---|
| E3-01 | `ej3/E3-01-sqli-poc.png` | SQLi explotada | pendiente |
| E3-02 | `ej3/E3-02-sqli-fix.png` | Mismo ataque tras el parche | pendiente |
| E3-03 | `ej3/E3-03-xss-reflejado-poc.png` | XSS reflejado | pendiente |
| E3-04 | `ej3/E3-04-xss-almacenado-poc.png` | XSS almacenado | pendiente |
| E3-05 | `ej3/E3-05-command-injection-poc.png` | Command injection | pendiente |
| E3-06 | `ej3/E3-06-idor-poc.png` | IDOR | pendiente |
| E3-07 | `ej3/E3-07-md5-hashes.png` | Contraseñas en MD5 en la base | pendiente |
| E3-08 | `ej3/E3-08-verificacion-post-fix.png` | Re-test de todos los ataques | pendiente |

### Ejercicio 4 — Informe

| ID | Archivo | Qué demuestra | Estado |
|---|---|---|---|
| E4-01 | `ej4/E4-01-portada.png` | Portada del informe | pendiente |
| E4-02 | `ej4/E4-02-tabla-hallazgos.png` | Tabla con CVSS y ATT&CK | pendiente |

## Archivos tecnicos (no imagen)

| ID | Archivo | Que demuestra |
|---|---|---|
| E1-CAP1 | `01-wifi/capturas/wpa2-handshake.pcap` | Handshake de 4 vias completo del AP `lab-wifi` |

## Registro de hashes

| ID | SHA-256 |
|---|---|
| | |
