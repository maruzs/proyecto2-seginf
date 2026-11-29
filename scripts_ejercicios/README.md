# Scripts del proyecto, ordenados por ejercicio y máquina

Copia ordenada de los scripts que se usaron en el laboratorio. **Los originales
siguen en `01-wifi/scripts/` y `02-mitm/scripts/`**: aquí solo están agrupados
para poder ejecutarlos y explicarlos en orden.

Cada script lleva en la cabecera: máquina donde corre, orden, prerrequisitos y
resultado esperado. Dentro, cada comando explica sus parámetros.

## Mapa de máquinas

| Alias SSH | IP de laboratorio | Rol |
|---|---|---|
| `parrot` | `10.10.10.10` | atacante y AP virtual |
| `gw` | `10.10.10.1` | gateway, sitio HTTPS y DVWA |
| `victim` | `10.10.10.20` | víctima |

## Orden general

1. **Ejercicio 1** (`ejercicio1/parrot/`): 01 → 08. WiFi completo.
2. **Ejercicio 2** (`ejercicio2/`): `gw/01` → `victim/01` → `parrot/01` → `parrot/02` → `parrot/03`.
3. **Ejercicio 3** (`ejercicio3/`): `gw/01` (vulnerable) → desplegar parches → `gw/02` (verificar) → `host/01` (informe).

## Cosas que se perdieron al reiniciar y cómo se recuperan

| Se pierde | Se recupera con |
|---|---|
| radios y nombres (`ap0`, `sta0`, `mon0`) | `ejercicio1/parrot/01-wifi-up.sh` |
| procesos `hostapd` / `wpa_supplicant` | `02-ap-up.sh` (o el que corresponda) |
| nada del gateway ni de DVWA | persiste en disco |
