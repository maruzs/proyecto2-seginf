# Bitácora — Ejercicio 2: MITM, cifrado y defensa en tránsito

**Escenario:** `intnet-lab` con atacante, víctima y gateway. El ataque es real sobre un segmento
aislado; el servicio HTTPS también es propio.

## Checklist de cierre

### Fase A — Ataque
- [ ] ARP spoofing entre víctima y gateway funcionando; sé ver la tabla ARP envenenada en la víctima.
- [ ] Tráfico de la víctima pasando por mí (lo veo en el .pcap del atacante).
- [ ] DNS spoofing o redirección a un servicio propio, funcionando.
- [ ] Credenciales o datos sensibles en texto plano visibles en Wireshark, con el filtro correcto.
- [ ] Sé explicar por qué la víctima no nota nada y qué es un gratuito ARP.

### Fase B — Defensa con TLS
- [ ] Servicio HTTPS propio con certificado (propio o autofirmado).
- [ ] Repetí el MITM: el tráfico sigue pasando por mí pero **no puedo leerlo**.
- [ ] Captura comparativa: HTTP en claro vs. TLS ilegible.
- [ ] Provocado el intento de downgrade / SSL stripping y mostrado que falla con HSTS.
- [ ] Provocado el certificado autofirmado y mostrado la alerta del cliente.
- [ ] Sé explicar HSTS, su límite (primer acceso) y qué añade `preload`.

### Fase C — Criptografía aplicada
- [ ] Identifiqué en el handshake observado: intercambio de claves, cifrado simétrico, hash/integridad y firma del certificado.
- [ ] Distingo con ejemplos hash vs. simétrico vs. asimétrico (sin confundirlos).
- [ ] Sé explicar por qué MD5/SHA-1 ya no son aceptables aquí.
- [ ] Sé explicar qué es forward secrecy y por qué TLS 1.3 lo garantiza con ECDHE.

## Evidencia mínima

| Archivo | Qué demuestra |
|---|---|
| `02-mitm/capturas/http-credenciales.pcap` | Credenciales en claro |
| `02-mitm/capturas/tls-ilegible.pcap` | TLS que no se puede descifrar |
| `02-mitm/configs/nginx-*.conf` | Servicio propio y HSTS |
| `evidencias/ej2/` | Capturas de Wireshark, alerta de certificado, intento de stripping |

## Preguntas de defensa de este bloque

1. ¿Cómo envenena ARP la tabla de la víctima y cómo se detecta?
2. Si el tráfico sigue pasando por el atacante, ¿qué impide leerlo exactamente?
3. ¿Qué es SSL stripping y por qué HSTS lo frustra? ¿Qué pasa la primera vez?
4. ¿Por qué un certificado autofirmado genera alerta y en qué caso el atacante podría evitarla?
5. Diferencia entre hash, cifrado simétrico y cifrado asimétrico, con un uso real de cada uno.
6. ¿Por qué MD5 y SHA-1 están prohibidos en TLS y qué los reemplazó?
7. ¿Qué es forward secrecy y qué pasaría si el atacante guarda hoy el tráfico y roba la clave mañana?

## Notas libres

______________________________________________________________________________
