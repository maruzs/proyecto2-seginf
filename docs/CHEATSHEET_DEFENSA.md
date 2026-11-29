# Hoja de defensa (una página)

## Datos del laboratorio

| Dato | Valor |
|---|---|
| Atacante | `parrot` 10.10.10.10 · AP virtual `lab-wifi` · BSSID `02:00:00:00:00:00` |
| Víctima | `lab-victim` 10.10.10.20 |
| Gateway | `lab-gw` 10.10.10.1 · sitio `intranet.lab` · DVWA `/dvwa` |
| Red interna | `intnet-lab` (VirtualBox, sin salida a la LAN real) |
| Clave WPA2 débil | `lab12345` · clave fuerte `Xk9mQ2vL7pZq!` |
| Credenciales de prueba | `vboxuser` / `ClaveDePrueba123` · DVWA `admin`/`password` y `gordonb`/`abc123` |

## Números que debo recordar

| Métrica | Valor |
|---|---|
| Handshake capturado | 1 handshake, 1.038 paquetes |
| Clave recuperada | `lab12345` en **7 s** |
| Tasa aircrack | 12.573 k/s |
| Tasa hashcat (modo 22000, CPU) | 12.482 H/s (real) · 15.489 H/s (benchmark) |
| Transición WPA3/WPA2 | crackeada, 10.743 H/s |
| SAE | 0 hashes escritos |
| Passphrase fuerte | `Exhausted`, 0/1 |
| `ap_isolate` | 100 % packet loss |
| Tráfico capturado | HTTP 12 paquetes · TLS 17 paquetes |

## Los 9 hallazgos

| ID | Qué | Sevieridad | Estado |
|---|---|---|---|
| H-01 | Clave WPA2 débil | Media 6.5 | Corregido |
| H-02 | ARP spoofing sin protección L2 | Alta 8.1 | Mitigado |
| H-03 | Credenciales por HTTP | Alta 7.5 | Corregido |
| H-04 | Modo transición (downgrade) | Media 5.9 | Corregido |
| H-05 | SQLi | Crítica 8.8 | Corregido |
| H-06 | XSS R y S | Media 6.1 | Corregido |
| H-07 | Command injection | Crítica 8.8 | Corregido |
| H-08 | IDOR | Media 6.5 | Corregido |
| H-09 | MD5 sin salt | Media 5.9 | Pendiente |

## Los 5 commits de corrección

```
989894f fix(sqli): consulta parametrizada
8db4f67 fix(xss-r): escapa la salida del parametro name
f376542 fix(xss-s): escapa la salida del libro de visitas
61c75cc fix(cmdi): valida la IP y usa escapeshellarg
0d587ce fix(authz): exige rol admin
```
Baseline vulnerable: `e531814`.

## Tres decisiones de diseño (las que preguntan)

1. **Red interna, no puente**: aislamiento legal; con puente el ARP spoofing habría tocado la red doméstica.
2. **Radios virtuales (`mac80211_hwsim`)**: el enunciado permite hostapd sobre «su propio SO»; reproducible y sin depender de que un adaptador inyecte.
3. **Víctima ruteada por el gateway**: sin eso no hay «en medio» que ocupar.

## Dos límites declarados (dilos tú antes)

1. **WEP**: el AP levantó, pero las radios virtuales no dieron diversidad de IVs (60 de 5.000) y PTW no se completó.
2. **MD5**: pendiente porque migrar exige rehash al login.

## Respuestas de una línea

- **¿Por qué el ataque es offline?** El handshake trae el MIC; se verifica sin tocar el AP.
- **¿Qué deriva el handshake?** PMK = PBKDF2(clave, SSID, 4096) → PTK con los nonces y las MAC.
- **¿Por qué SAE resiste?** Cada intento deriva una clave distinta: no hay nada que comparar offline.
- **¿Qué es KRACK?** Reinstalación de clave en el 4-way handshake → reutilización de nonce.
- **¿Qué es PMF?** 802.11w: autentica deauth/disassoc; el deauth falsificado se descarta.
- **¿Qué rompe `ap_isolate`?** El ARP spoofing: sin reenvío unicast entre clientes no hay MITM.
- **¿Por qué no se descifra el pcap TLS?** ECDHE efímero (PFS) + AEAD.
- **¿Límite de HSTS?** Primer acceso, antes de recibir el header.
- **¿Hash vs cifrado?** El hash no se revierte y no lleva clave; el cifrado sí.
- **¿Por qué consulta parametrizada?** Separa código de datos; filtrar comillas es evadible.
- **¿Por qué escapar en salida?** El contexto (HTML/atributo/JS) determina la codificación.
- **¿Cómo se corrige IDOR?** Comprobando en el servidor que el recurso es del usuario o que es admin.
