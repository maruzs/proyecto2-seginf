# Bitácora general del proyecto

> Registro cronológico de lo hecho, las decisiones y su justificación.
> La evidencia vive en `evidencias/` y se indexa en `evidencias/registro_evidencia.md`.
> Las bitácoras por ejercicio (`bitacora/01-wifi.md`…) tienen el detalle técnico.

---

## 2026-11-25 — Diseño y montaje

**Hecho**
- Análisis del enunciado y plan por ejercicios (`plan-8h.md`).
- Repositorio creado con estructura, `scope.md`, `RED.md`, plantillas de bitácora y de informe.
- VirtualBox: Parrot ajustado a 6 GB / 4 CPU, Adaptador 2 en red interna `intnet-lab` con modo promiscuo «Permitir todo».
- Snapshot `pre-lab` de Parrot.
- VM `lab-victim` (Debian 13 con GNOME) instalada; clonada como `lab-gw` con MAC regenerada.
- Red: víctima `10.10.10.20`, gateway `10.10.10.1`, NAT de VirtualBox por `enp0s3`.
- Gateway: `ip_forward=1`, MASQUERADE y reglas FORWARD persistidas con `netfilter-persistent`.
- Apache + PHP 8.4 sirviendo DVWA; nginx deshabilitado.

**Decisiones**
| Decisión | Motivo |
|---|---|
| WiFi con `mac80211_hwsim` (radios virtuales) en vez de hardware | El enunciado permite "su propio SO" con hostapd; es reproducible, no depende de que el adaptador inyecte y evita interferencias. Se declara en el informe. |
| Red interna `intnet-lab` y no «Adaptador puente» | Aislamiento total: ningún paquete puede alcanzar la red doméstica, que está fuera de alcance. |
| `intnet` renombrada a `intnet-lab` | La VM `DC-1` ya usaba `intnet`; se evita que se cuele en el laboratorio. |
| Usuario `vboxuser` en ambas Debian | Es el usuario de la imagen; se documenta y se ajustan todos los comandos. |
| Apache + `mod_php` para DVWA, nginx deshabilitado | DVWA está diseñado para Apache; nginx competía por el puerto 80. |
| La víctima conserva su ruta por defecto por el NAT | Permite instalar paquetes durante la preparación. Se cambiará a `10.10.10.1` en el Ej.2. |
| Trabajo por SSH y VMs headless | Evita depender del portapapeles de VirtualBox (Guest Additions no instaladas) y acelera el trabajo. |
| Claves SSH + `sudo` sin contraseña en las VMs | Fricción cero en un entorno de laboratorio desechable. Reversible borrando `/etc/sudoers.d/90-lab`. |

**Incidencias y causa**
- `apt` fallaba con "Temporary failure resolving": no era DNS, era un perfil `nat-lab` duplicado en NetworkManager sin gateway; `nmcli con up nat-lab` activaba el incompleto. Se resolvió borrando el perfil por UUID.
- Apache no arrancaba: nginx ya ocupaba el puerto 80.
- `netfilter-persistent save` guardó una tabla vacía porque las reglas `iptables` se ejecutaron antes de tener el paquete instalado.

---

## 2026-11-26 — Infraestructura cerrada

**Hecho**
- Snapshots buenos: `pre-lab-gw-ok` y `pre-lab-victim-ok`.
- Verificación de extremo a extremo: víctima → gateway por ICMP, DVWA respondiendo 301.
- Documentado el estado real en `RED.md` (interfaces, accesos, servicios).

**Decisión**: el acceso desde Arch se hace por reenvío de puertos NAT (2222 víctima, 2223 gateway) y no por carpeta compartida, porque las Guest Additions no están instaladas.

---

## 2026-11-27 — Ej.1: preparación

**Hecho**
- `ssh-copy-id` instaló la clave y se habilitó `sudo` sin contraseña en ambas VMs.
- Se detectó que `ssh-copy-id` instaló `id_github_personal` en vez de `id_ed25519`; se reinstaló la correcta y se fijó en `~/.ssh/config`.
- Radios virtuales cargadas: `modprobe mac80211_hwsim radios=4` → `phy#0..#3` (`wlan0`…`wlan3`), todas `managed`.
- Configuración base del AP y del cliente escrita en `01-wifi/configs/` y copiada a la víctima para transferirla a Parrot.

**Pendiente inmediato**
- Renombrar radios (`ap0`, `sta0`, `mon0`, `sta1`) y poner `mon0` en modo monitor.
- Levantar el AP en WPA2, asociar el cliente y capturar el 4-way handshake.
- Diccionario con medición de H/s; WEP; WPA3-SAE y modo transición; hardening.

---


## 2026-11-27 (tarde) — Acceso SSH a Parrot y preparación del AP

**Hecho**
- `sshd` habilitado en Parrot; reenvío de puerto en la red NAT de VirtualBox con
  `VBoxManage natnetwork modify --port-forward-4 "ssh-parrot:tcp:[]:2224:[10.0.2.4]:22"`.
  El gestor de NAT Networks no aparece en *Preferencias* de VirtualBox 7.2: está en
  *Archivo → Herramientas → Network Manager*, y `natnetwork show` no existe (se usa `list`).
- Clave SSH y `sudo` sin contraseña instalados también en Parrot (usuario `user`).
- Detectado que `ssh` no interactivo en Parrot no incluye `/usr/sbin` en el `PATH`: por eso
  `iw`, `hostapd` y `wpa_supplicant` parecían no estar instalados. Se corrige exportando el PATH.
- Cargadas 4 radios `mac80211_hwsim` y renombradas a `ap0`, `sta0`, `mon0`, `sta1`;
  `mon0` en modo monitor; `enp0s8` con `10.10.10.10/24` (perfil `lab-intnet`).
- Configuración base escrita en `~/lab/` dentro de Parrot y versionada en `01-wifi/configs/`.
- Script de arranque `01-wifi/scripts/wifi-up.sh` para repetir todo tras un reinicio:
  las radios, los nombres y el modo monitor **no** sobreviven al reboot; el perfil de red sí.

**Decisión**
- El estado volátil del laboratorio WiFi (módulo, nombres, monitor) se encapsula en un script
  idempotente en vez de repetir comandos a mano. El perfil `lab-intnet` persiste porque
  NetworkManager lo guarda en disco.

**Pendiente**
- Levantar el AP, asociar el cliente y capturar el handshake (con la VM encendida).


## 2026-11-27 (tarde-noche) — Handshake WPA2 capturado

**Hecho**
- Corregido el `hostapd.conf`: los comentarios al final de la linea rompen el parser
  (`driver='nl80211 # ...'`). Van en lineas propias.
- Handshake de 4 vias capturado con `airodump-ng` + deauth controlado con `aireplay-ng`.
  Evidencia: `01-wifi/capturas/wpa2-handshake.pcap` (1036 paquetes, `WPA (1 handshake)`).
- Script `01-wifi/scripts/ap-up.sh` para levantar AP + cliente de forma reproducible.

**Incidencias y causa**
- `aireplay-ng: Invalid AP MAC address`: las variables `$BSSID`/`$STA` se habian definido en
  otra terminal; cada shell tiene su propio entorno. Se usan direcciones literales.
- `airodump-ng` no sobrescribe: si `wpa2-01.cap` existe escribe `wpa2-02.cap`. Se reviso el
  archivo viejo con 2 paquetes. Moraleja: prefijo nuevo o `rm` antes de capturar.
- `wpa_supplicant` no autenticaba (`Operation already in progress`): habia dos instancias
  (la del sistema por D-Bus y la manual) y ademas el P2P-device de `mac80211_hwsim` fallaba.
  Solucion: detener `wpa_supplicant.service`, `p2p_disabled=1` en el config y reiniciar el AP
  para borrar el estado de asociacion viejo.
- Los radios y nombres de interfaz no sobreviven al reinicio de la VM: se restauran con
  `wifi-up.sh`.

**Pendiente**
- Diccionario con medicion de H/s y tabla de tiempos por complejidad.
- WEP, WPA3-SAE con modo transicion, y las contramedidas con re-ataque.
- Capturas E1-01 a E1-12.


## 2026-11-27 (noche) — Ejercicio 1 cerrado

**Resultados medidos**

| Prueba | Resultado |
|---|---|
| Handshake WPA2 capturado | 1 handshake, 1038 paquetes |
| Diccionario WPA2 (200k candidatas) | `lab12345` recuperada en 7 s |
| Tasa aircrack / hashcat | 12.573 k/s · 12.482-15.489 H/s |
| WPA3-SAE intento offline | `no hashes written` (no hay material crackeable) |
| Modo transicion (downgrade) | Handshake WPA2 capturado y crackeado, 10.743 H/s |
| PMF obligatorio + deauth | Cliente permanece conectado |
| `ap_isolate=1` | 100% packet loss entre clientes del mismo AP |
| Passphrase fuerte (13 caracteres) | `Status: Exhausted` con la misma lista |

**Decisiones y hallazgos**
- El deauth en modo transicion no funciono porque el cliente negocio PMF y descarto las tramas
  sin proteccion: se fuerza la reasociacion reiniciando `wpa_supplicant`. Es evidencia de que PMF sirve.
- WEP: el AP levanta (`AP-ENABLED`) pero la reinyeccion con radios virtuales no genera diversidad de
  IVs (60 de 5.000). Se documenta como limitacion del entorno; la debilidad se explica tecnicamente.
- `/tmp` en Parrot es tmpfs de 2,9 GB y se lleno con las capturas: los archivos de trabajo pasan a
  `~/lab`.
- El monitor debe estar en el mismo canal que el AP antes de usar `aireplay-ng`; si no, espera un
  beacon que nunca llega y se cuelga.

**Evidencia**: E1-01 a E1-13 en `evidencias/ej1/`.


## 2026-11-27 (noche) — Ejercicio 2 cerrado y DVWA listo

**Escenario montado en `lab-gw`**
- Sitio `intranet.lab` con formulario de login en HTTP (80) y HTTPS (443) con certificado
  autofirmado y `Strict-Transport-Security: max-age=300`.
- `dnsmasq` resuelve `intranet.lab` a `10.10.10.1`.
- La víctima se cambió para rutear por `10.10.10.1` (antes salía por su NAT): es requisito para
  que el atacante pueda ponerse en medio.
- DVWA desplegado en `http://10.10.10.1/dvwa`, base de datos creada (4 tablas), login
  `admin/password` funcionando y nivel de seguridad `low` por configuración.

**Ataque ejecutado**
- `bettercap` no logró el spoof: no detectaba el gateway porque Parrot no tiene ruta por defecto
  por `enp0s8`. Se cambió a `arpspoof -i enp0s8 -t 10.10.10.20 -r 10.10.10.1`.
- Envenenamiento verificado: la víctima resolvía `10.10.10.1` a la MAC del atacante
  (`08:00:27:be:65:ba`). Al cortar `arpspoof`, la tabla ARP se restauró sola.
- Capturado con `tcpdump` a `.pcap` y extraído con `tshark`: POST con
  `username=vboxuser&password=ClaveDePrueba123` en claro.
- Mismo POST por HTTPS: solo tipos TLS 20/22/23, sin contenido legible.
- `openssl s_client -verify_return_error`: `verify error:num=18:self-signed certificate`.
- Handshake observado: TLS 1.3, `TLS_AES_256_GCM_SHA384`, firma `rsa_pss_rsae_sha256`.

**Hallazgo relevante**: el cuerpo del POST se mostraba en hexadecimal porque `tshark` no lo
considera texto imprimible; se decodifica con `xxd -r -p`.

**Pendiente del Ej.2**: SSL stripping (E2-07), opcional.

**Evidencia**: E2-01 a E2-06 y E2-08 en `evidencias/ej2/`; pcaps en `02-mitm/capturas/`.


## 2026-11-29 — Ejercicio 3 y cierre del informe

**Explotación (estado vulnerable, commit e531814)**
- SQLi con `UNION SELECT user,password FROM users`: expuso usuarios y hashes MD5.
- XSS reflejado: `<script>alert(document.cookie)</script>` devuelto sin escapar.
- XSS almacenado: script persistido en el libro de visitas.
- Command injection: `127.0.0.1;id` ejecutó `id` como `www-data`.
- IDOR: el usuario `gordonb` (sin rol admin) obtuvo los datos de los cinco usuarios.

**Remediación (un commit por vulnerabilidad)**
- SQLi: consulta preparada con `mysqli_prepare` y `bind_param`.
- XSS reflejado: `htmlspecialchars(ENT_QUOTES, UTF-8)` en la salida.
- XSS almacenado: escape de salida en `dvwaGuestbook()`.
- Command injection: `filter_var(FILTER_VALIDATE_IP)` + `escapeshellarg`.
- IDOR: comprobación de rol admin independiente del nivel de seguridad.

**Verificación posterior**: 0 hashes expuestos, 0 scripts ejecutables, IP rechazada y
`Access denied`. Evidencia E3-01 (antes) y E3-08 (después).

**Informe**: 3 páginas, generado con `04-informe/build_informe.py` a DOCX y PDF.

**Decisiones**
- Se descartó el video por indicación del estudiante.
- Se declara WEP como limitación del entorno y H-09 (MD5) como pendiente de migración.


## 2026-11-29 (noche) — DNS spoofing y cierre de huecos

**Hecho**
- `arpspoof` (ambos sentidos) + `dnsspoof -f hosts` + servidor falso en el atacante.
- La víctima resolvió `intranet.lab` a `10.10.10.10` y recibió el sitio falso manteniendo el
  dominio en la barra de direcciones. Al cortar los procesos, volvió a `10.10.10.1`.
- Versionados el log del AP (`01-wifi/logs/hostapd-wpa2.log`) y la tabla de tiempos
  (`evidencias/ej1/E1-14-tabla-tiempos.txt`).
- Recuperada la captura E1-02 (AP-ENABLED) que faltaba en el registro.

**Medicion de tiempos (salida real del script 04)**
| Patron | Espacio de claves | Tiempo a ~12.5k H/s |
|---|---|---|
| 6 minusculas | 3,09x10^8 | 6,9 h |
| 8 minusculas | 2,09x10^11 | 194 dias |
| 6 mixto | 7,35x10^11 | 2 anos |
| 8 mixto | 6,63x10^15 | 16.854 anos |
| 10 mixto | 5,99x10^19 | 152 millones de anos |

## Registro de decisiones abiertas

| Tema | Estado | Nota |
|---|---|---|
| ¿Captura real con el TL-WN821N? | Opcional | Solo si inyecta; el laboratorio virtual ya cubre el ejercicio |
| Nº final de vulnerabilidades del Ej.3 | 5 obligatorias | 2 de reserva (fuerza bruta, misconfiguration) |
| Servicio TLS del Ej.2 | Apache con certificado autofirmado | Se añade HSTS y se documenta el límite del primer acceso |
