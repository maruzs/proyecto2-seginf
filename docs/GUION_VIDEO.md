# Guion del video demostrativo (8–10 min, cámara encendida)

## Preparación (15 min antes)

1. Encender **parrot** y **gw**. La víctima solo si vas a hacer el ARP en vivo.
2. Cuatro pestañas de terminal, cada una con su host:

| Pestaña | Comando | Prompt esperado |
|---|---|---|
| 1 | `cd ~/Desktop/Uni-2026-2/Seguridad_Informatica/Proyecto2SegInf/lab` | `maruzs@arch` |
| 2 | `ssh parrot` | `user@parrot` |
| 3 | `ssh gw` | `vboxuser@lab-gw` |
| 4 | `ssh victim` (opcional) | `vboxuser@lab-victim` |

3. Fuente del terminal a **16 pt**. Cerrar notificaciones y pestañas personales.
4. Abrir en el navegador: el repo en GitHub y `04-informe/informe.pdf`.
5. Probar el micrófono 10 segundos y borrar esa prueba.

## Grabación

- **OBS** o grabador de GNOME: pantalla + webcam en un recuadro (arriba a la derecha).
- 1080p, 30 fps. Hablar despacio: se nota cuando lees.
- Si algo falla, **no depures en cámara**: pasa a la captura de evidencia y sigue.

## Guion

### 0:00–0:50 · Presentación

Mostrar la terminal 1 y el árbol del repo:

```bash
ls
git log --oneline | head -5
```

Decir: quién eres, qué pide el proyecto (auditoría y hardening en tres frentes) y que
todo está en un repositorio con historial de commits.

### 0:50–3:30 · Ejercicio 1 — WiFi

```bash
# pestaña parrot
aircrack-ng ~/lab/cap-01.cap | tail -5
hashcat -m 22000 ~/lab/hs.22000 ~/lab/wl.txt --show
```

Mostrar y explicar: handshake capturado tras un deauth controlado; clave recuperada en
7 s; ataque offline porque el MIC se verifica localmente; tasa 12.482 H/s.

Después abrir las capturas (no ejecutar ataques en vivo):
`evidencias/ej1/E1-09b`, `E1-12`, `E1-11`. Explicar SAE, PMF y `ap_isolate`.

### 3:30–5:30 · Ejercicio 2 — MITM y TLS

En vivo, 30 segundos (opcional pero impacta):

```bash
# pestaña parrot
sudo sysctl -w net.ipv4.ip_forward=1
sudo arpspoof -i enp0s8 -t 10.10.10.20 -r 10.10.10.1
# pestaña victim, mientras corre:
ip neigh | grep 10.10.10.1
```

Cortar con `Ctrl+C` y verificar que la tabla ARP se restaura.

Luego, desde archivos ya capturados:

```bash
tshark -r ~/lab/mitm-http.pcap -Y "http.request.method==POST" -T fields -e http.file_data | xxd -r -p
tshark -r ~/lab/mitm-tls.pcap -Y "tls" -T fields -e tls.record.content_type | sort | uniq -c
openssl s_client -connect 10.10.10.1:443 -tls1_3 </dev/null 2>/dev/null | grep -E "Protocol|Cipher"
```

Explicar: mismas credenciales, dos resultados; forward secrecy; HSTS y su límite.

### 5:30–8:30 · Ejercicio 3 — Aplicación web

```bash
# pestaña gw
bash ~/lab/e3-02-verify.sh
```

Mostrar que los cinco ataques fallan. Luego, en la pestaña 1:

```bash
git log --oneline | head -8
git show 989894f | head -25
```

Explicar: estado vulnerable en `e531814`, una corrección por commit, consulta
parametrizada vs filtrar comillas, escape en salida, autorización en servidor.

### 8:30–9:30 · Cierre

Mostrar `informe.pdf` (tabla de hallazgos y ATT&CK) y el repo en GitHub. Cerrar con los
límites declarados: WEP por el entorno y MD5 pendiente.

## Qué NO mostrar

- Redes de terceros o la red doméstica.
- Credenciales reales (las del laboratorio son de prueba y se pueden mostrar).
- Intentos fallidos largos: edita o corta.

## Después

Subir a YouTube (no listado) o Drive, y pegar el enlace en el README del repo.
