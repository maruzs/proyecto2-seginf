# Bitácora — Ejercicio 1: red inalámbrica

**Escenario:** AP propio con hostapd sobre radios virtuales `mac80211_hwsim` dentro de la VM Parrot.
El enunciado lo permite explícitamente («Raspberry Pi con hostapd […] o una VM con adaptador
inalámbrico dedicado, o su propio SO»).

## Checklist de cierre

### Fase A — Reconocimiento
- [ ] Tres radios cargadas y visibles; sé cuál es AP, cuál cliente y cuál monitor.
- [ ] AP levantado con SSID `lab-wifi`; beacon visible desde el monitor.
- [ ] Cliente asociado; lo veo en el monitor y en el AP.
- [ ] Sé explicar qué es un beacon, una asociación y un 4-way handshake **sin leer apuntes**.

### Fase B — Captura del handshake
- [ ] Handshake WPA2 capturado en un `.pcap` que puedo volver a abrir.
- [ ] Verifiqué que el handshake está completo (no solo el beacon).
- [ ] Deauth controlado contra mi propio BSSID, y sé decir por qué el cliente se reconecta.
- [ ] Sé explicar los 4 mensajes del handshake y para qué sirve cada uno.

### Fase C — Diccionario medido
- [ ] Clave débil configurada por mí y crackeada con un diccionario pequeño.
- [ ] Registré **tasa (H/s)** y **tiempo**, no solo «funcionó».
- [ ] Repetí con complejidad creciente y tengo una tabla tiempo/tasa vs. longitud y juego de caracteres.
- [ ] Sé explicar por qué el ataque es offline y por qué la tasa depende del hardware.

### Fase D — Comparación de protocolos
- [ ] WEP configurado y roto (o fallo documentado con causa técnica).
- [ ] WPA2-PSK repetido; sé explicar la debilidad estructural y qué es KRACK.
- [ ] WPA3-SAE configurado; capturé su handshake y expliqué por qué **no** hay diccionario offline.
- [ ] Probé el modo transición y expliqué el downgrade.
- [ ] Sé explicar SAE/Dragonfly a grandes rasgos y qué mitiga de KRACK.

### Fase E — Hardening y re-ataque
- [ ] Al menos 3 contramedidas implementadas y verificadas.
- [ ] Repetí el ataque sobre la red endurecida y mostré el efecto medible.
- [ ] Sé explicar por qué `ap_isolate=1` rompe el ataque del Ej.2.

## Evidencia mínima

| Archivo | Qué demuestra |
|---|---|
| `01-wifi/configs/` | Las tres configuraciones (WEP, WPA2, WPA3) y la endurecida |
| `01-wifi/capturas/*.pcap` | Handshake WPA2, SAE, WEP |
| `evidencias/ej1/` | Capturas de pantalla de la captura, del crack y del re-ataque |
| Tabla de tiempos | Tasas y tiempos por complejidad de clave |

## Preguntas de defensa de este bloque

1. ¿Por qué WEP es trivialmente vulnerable y qué papel juega el IV de 24 bits?
2. ¿Qué es exactamente KRACK y por qué WPA3 lo mitiga?
3. Si el handshake SAE no se puede atacar offline, ¿por qué el proyecto pide un ataque de diccionario?
4. ¿Qué diferencia hay entre PMKID y un handshake de 4 vías para el cracking?
5. ¿Qué hace `ap_isolate` a nivel de reenvío y por qué eso mata el ARP spoofing?
6. ¿Por qué el filtrado MAC no es una contramedida real?

## Notas libres

______________________________________________________________________________
