# Proyecto Unidad 2 — Seguridad Informática (2026-2)

Repositorio de trabajo del proyecto: auditoría y hardening de red inalámbrica, MITM/TLS y
seguridad en el desarrollo web.

## Documentación viva

| Archivo | Para qué |
|---|---|
| [docs/BITACORA.md](docs/BITACORA.md) | Qué se hizo, cuándo y por qué (decisiones) |
| [docs/COMANDOS.md](docs/COMANDOS.md) | Referencia de cada comando y sus flags |
| [docs/CONCEPTOS.md](docs/CONCEPTOS.md) | Conceptos para la defensa, con flujos |
| [evidencias/registro_evidencia.md](evidencias/registro_evidencia.md) | Índice de evidencia con IDs y hashes |

## Cómo está organizado

```
lab/
├── plan-8h.md              Cronograma de la sesión larga y líneas de corte
├── RED.md                  Topología, IPs y nombres de interfaces (lo llenas tú)
├── scope.md                Alcance autorizado (se cita en el informe)
├── bitacora/               Tu registro de cada bloque: comando, por qué, salida, interpretación
│   ├── 00-plantilla.md
│   ├── 01-wifi.md
│   ├── 02-mitm.md
│   └── 03-web.md
├── evidencias/             Capturas, pcaps y manifiesto con hashes
├── 01-wifi/                Configs de hostapd/wpa_supplicant, capturas, scripts propios
├── 02-mitm/                Capturas HTTP/TLS, configs de nginx/dnsmasq
├── 03-web/                 Fork de DVWA con el baseline vulnerable y un commit por fix
└── 04-informe/             Informe PTES, tabla de hallazgos y banco de preguntas de defensa
```

## Convención de commits

Mensajes en inglés, imperativo, con alcance entre paréntesis:

```
chore(lab): inicializa repositorio y plantillas
feat(wifi): captura handshake WPA2 del AP de laboratorio
feat(wifi): mide ataque de diccionario contra clave debil
harden(wifi): activa SAE y PMF, demuestra que el deauth falla
feat(mitm): intercepta credenciales HTTP con ARP spoofing
fix(sqli): parametriza la consulta de busqueda de usuarios
fix(xss): escapa la salida del libro de visitas
docs(report): agrega resumen ejecutivo
```

Para el Ej.3, el historial debe mostrar: **un commit con la app vulnerable tal cual** (etiqueta
`vulnerable-baseline`) y luego **un commit por corrección**. Nunca un único commit final.

## Convención de evidencia

| Tipo | Dónde | Nombre |
|---|---|---|
| Captura de pantalla | `evidencias/ej1/` | `01-handshake-capturado.png` |
| Pcap / captura | `01-wifi/capturas/` | `wpa2-handshake.pcap` |
| Salida de terminal | `evidencias/ej1/` | `02-hashcat-salida.txt` |
| Config usada | `01-wifi/configs/` | `hostapd-wpa2.conf` |

Cada archivo de evidencia se registra en `evidencias/MANIFEST.md` con su hash SHA-256 y una línea
de qué demuestra. Eso es lo que convierte una carpeta de imágenes en una cadena de evidencia.

## Estado

| Bloque | Estado |
|---|---|
| Andamiaje del repo | listo (plantillas creadas) |
| Fase 0: infraestructura | lista (3 VMs, `intnet-lab`, gw con NAT, snapshots `pre-lab-*-ok`) |
| Ej.1 WiFi | pendiente |
| Ej.2 MITM/TLS | pendiente |
| Ej.3 Web | pendiente |
| Ej.4 Informe | pendiente |
| Video | pendiente |
| Defensa simulada | pendiente |

Actualiza esta tabla al cerrar cada bloque: te sirve para saber qué falta sin releer nada.

## Arranque

```bash
git add -A
git commit -m "chore(lab): inicializa repositorio y plantillas"
```

Luego abrir `plan-8h.md` y empezar por el pre-flight.
