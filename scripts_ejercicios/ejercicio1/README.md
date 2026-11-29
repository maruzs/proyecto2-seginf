# Ejercicio 1 — Red inalámbrica (15 puntos)

Todos los scripts corren en **parrot**. Orden estricto:

| # | Script | Qué hace | Esperado |
|---|---|---|---|
| 01 | `01-wifi-up.sh` | carga 4 radios, renombra, monitor, IP | `mon0 type monitor`, `enp0s8 10.10.10.10` |
| 02 | `02-ap-up.sh` | AP WPA2 + cliente | `Connected ... SSID: lab-wifi` |
| 03 | `03-captura-handshake.sh` | deauth controlado + captura + verificación | `WPA (1 handshake)` |
| 04 | `04-diccionario-y-tiempos.sh` | aircrack, hashcat y tabla por complejidad | `KEY FOUND [ lab12345 ]` |
| 05 | `05-wep-ap.sh` | AP en WEP | `AP-ENABLED` (crackeo limitado por el entorno) |
| 06 | `06-sae-ap.sh [transition]` | WPA3-SAE / modo transición | SAE: sin material; transición: handshake atacable |
| 07 | `07-hardening-ap.sh` | AP endurecido + dos clientes | `lab-wifi-hard` con 2 clientes |
| 08 | `08-verificar-hardening.sh` | repite los ataques | 100 % loss, deauth sin efecto, `Exhausted` |

05 y 06 son excluyentes con 02: cada uno levanta su propio AP.

## Qué debes poder explicar de cada uno

- **01**: por qué `nmcli device set managed no` y por qué `ip link set down` antes de renombrar.
- **02**: por qué se detiene `wpa_supplicant.service` y por qué el ciclo down/up.
- **03**: por qué el archivo se borra *antes* y por qué el deauth va *durante* la captura.
- **04**: por qué el ataque es offline y por qué el tiempo depende del espacio de claves, no de la tasa.
- **05**: WEP = RC4 + IV de 24 bits → reutilización de keystream.
- **06**: SAE da forward secrecy por intento; el modo transición devuelve la debilidad de WPA2.
- **07/08**: PMF protege el deauth; `ap_isolate` corta el unicast entre clientes.
