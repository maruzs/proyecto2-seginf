# Ejercicio 2 — MITM, TLS y criptografía (20 puntos)

| # | Script | Máquina | Qué hace |
|---|---|---|---|
| 01 | `gw/01-sitio-y-dns.sh` | gw | sitio HTTP/HTTPS, certificado con SAN, HSTS, dnsmasq |
| 02 | `victim/01-enrutar-por-gateway.sh` | victim | ruta por defecto y DNS hacia `10.10.10.1` |
| 03 | `parrot/01-arpspoof.sh` | parrot | `ip_forward` + ARP spoofing bidireccional |
| 04 | `parrot/02-analizar-http.sh` | parrot | captura y decodifica las credenciales |
| 05 | `victim/02-generar-trafico.sh` | victim | POST por HTTP y por HTTPS |
| 06 | `parrot/03-analizar-tls.sh` | parrot | tipos TLS, handshake y error de certificado |

Orden real de ejecución: 01 → 02 → (03 y 04 en paralelo) → 05 → 06.

## Qué demuestra cada ataque

- **Por qué la víctima cambia de gateway**: sin eso no hay nadie "en medio".
- **`-addext subjectAltName`**: los clientes modernos ignoran el CN.
- **`ip_forward=1`**: un MITM silencioso reenvía; si no, corta la conexión.
- **HTTP vs HTTPS**: mismos bytes, distinto resultado por la clave de sesión.
- **PFS**: ECDHE hace que robar la clave privada después no sirva.
