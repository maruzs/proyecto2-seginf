# Construcción del laboratorio

Descripción del entorno sobre el que se ejecutaron los tres ejercicios. Todo el laboratorio es
propio y está aislado de la red de producción.

## Host e hipervisor

| Elemento | Versión / valor |
|---|---|
| Host | Arch Linux |
| Hipervisor | VirtualBox 7.2.22 con Extension Pack |
| Red de gestión | NAT / NAT Network con reenvío de puertos SSH |
| Red de pruebas | Red interna `intnet-lab`, sin salida a internet |

## Máquinas virtuales

| VM | Rol | RAM | vCPU | Adaptador 1 | Adaptador 2 | Reenvío SSH |
|---|---|---|---|---|---|---|
| `Parrot OS 7.3` | atacante y AP virtual | 6144 MB | 4 | NAT Network | `intnet-lab` (promiscuo: permitir todo) | 2224 |
| `lab-gw` | gateway, sitio HTTPS y DVWA | 1024 MB | 1 | NAT | `intnet-lab` | 2223 |
| `lab-victim` | víctima | 4096 MB | 2 | NAT | `intnet-lab` | 2222 |

Direccionamiento dentro de `intnet-lab`:

| Equipo | IP | Función |
|---|---|---|
| `lab-gw` | 10.10.10.1 | gateway, DNS y servidor web |
| `lab-victim` | 10.10.10.20 | cliente |
| Parrot | 10.10.10.10 | atacante |

La red interna es una decisión de alcance: con «adaptador puente» el envenenamiento ARP habría
alcanzado la red doméstica, que queda fuera del alcance del proyecto.

## Acceso a las máquinas

- Usuario único en las Debian: `vboxuser`; en Parrot: `user`.
- Acceso por SSH con llave ED25519 desde el host, mediante reenvío de puertos.
- `sudo` sin contraseña habilitado únicamente para las tareas del laboratorio.

## Red inalámbrica virtual

Las máquinas no disponen de tarjeta WiFi física, por lo que el punto de acceso se levanta sobre
radios virtuales del módulo `mac80211_hwsim` (cuatro radios):

| Interfaz | Función |
|---|---|
| `ap0` | punto de acceso (hostapd) |
| `sta0` | cliente principal |
| `sta1` | segundo cliente, para demostrar aislamiento |
| `mon0` | modo monitor, para captura e inyección |

Las interfaces se crean al cargar el módulo y se pierden al reiniciar la máquina; el script
`scripts_ejercicios/ejercicio1/parrot/01-wifi-up.sh` reproduce su creación y configuración.

## Servicios del gateway

| Servicio | Detalle |
|---|---|
| Apache 2.4 + PHP 8.4 | sitio `intranet.lab` en HTTP (80) y HTTPS (443) con HSTS |
| Certificado | X.509 autofirmado con SAN para `intranet.lab` y `10.10.10.1` |
| dnsmasq | resolución de `intranet.lab` a `10.10.10.1` |
| MariaDB 11.8 | base de datos de DVWA |
| DVWA 2.x | aplicación vulnerable en `/dvwa`, nivel de seguridad `low` |

## Verificación del entorno

```bash
VBoxManage list runningvms
ssh gw 'systemctl is-active apache2 dnsmasq'
ssh victim 'ip route | head -1'
ssh parrot 'iw dev | grep -E "Interface|type"'
```

Resultado esperado: las tres máquinas en ejecución, `active` en ambos servicios, ruta por defecto
`10.10.10.1` en la víctima y las cuatro interfaces inalámbricas con su tipo correcto.

## Reproducibilidad

El orden de ejecución de cada ejercicio, la máquina donde corre cada script y el resultado
esperado están en `scripts_ejercicios/README.md`. Cada script documenta en su cabecera los
prerrequisitos y los parámetros de cada comando.
