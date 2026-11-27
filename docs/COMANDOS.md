# Referencia de comandos

> **Dónde**: `host` = tu laptop Arch · `parrot` = VM atacante · `victim` = VM víctima · `gw` = gateway.
> Cada comando se explica una vez; si reaparece, se referencia aquí.
> En la defensa te pueden preguntar cualquier flag: esta es tu chuleta.

---

## VirtualBox (`host`)

| Comando | Para qué | Flags |
|---|---|---|
| `VBoxManage list vms` | Lista las VMs registradas | — |
| `VBoxManage snapshot <vm> take <nombre> --description "..."` | Crea un punto de restauración | `take` = crear; `--description` documenta el estado |
| `VBoxManage snapshot <vm> list` | Ver snapshots y cuál es el actual | — |
| `VBoxManage clonevm <vm> --name <nuevo> --register --mode all` | Clona una VM completa | `--name` nombre del clon; `--register` la registra en VBox; `--mode all` copia discos **y** snapshots; por defecto las MAC se regeneran |
| `VBoxManage modifyvm <vm> --memory 1024 --cpus 1` | Cambia RAM/CPU con la VM apagada | `--memory` en MB; `--cpus` núcleos |
| `VBoxManage modifyvm <vm> --natpf1 "ssh,tcp,,2223,,22"` | Reenvía un puerto del host al guest | `--natpf1` regla sobre el adaptador 1; formato `nombre,protocolo,ipHost,puertoHost,ipGuest,puertoGuest`; vacío = cualquiera |
| `VBoxManage modifyvm <vm> --natpf1 delete "SSH"` | Borra una regla de reenvío | el nombre debe coincidir exactamente |
| `VBoxManage showvminfo <vm> --machinereadable` | Volcado legible de la config | `--machinereadable` = `clave=valor` para `grep` |
| `VBoxManage startvm <vm> --type headless` | Arranca sin ventana | `headless` sin GUI; `gui` con ventana |
| `VBoxManage controlvm <vm> acpipowerbutton` | Apagado ordenado (como pulsar el botón) | `acpipowerbutton` = señal ACPI |

---

## SSH (`host` → VMs)

| Comando | Para qué | Flags |
|---|---|---|
| `ssh victim` | Entra usando el alias de `~/.ssh/config` | alias define host/puerto/usuario/clave |
| `ssh -p 2222 vboxuser@127.0.0.1` | Entra al puerto reenviado 2222 | `-p` puerto del **host**; `usuario@host` |
| `ssh -t victim 'comando'` | Ejecuta un comando remoto **con TTY** | `-t` asigna pseudo-terminal (necesario para que `sudo` pida contraseña) |
| `ssh-copy-id -i ~/.ssh/id_ed25519.pub -p 2222 vboxuser@127.0.0.1` | Instala tu clave pública en el guest | `-i` clave a instalar; `-p` puerto |
| `scp -P 2222 archivo vboxuser@127.0.0.1:/tmp/` | Copia archivos al guest | `-P` puerto (mayúscula, distinto de `ssh -p`); `-r` recursivo |
| `sudo -n true` | Prueba si sudo funciona sin contraseña | `-n` = no interactivo; útil para verificar NOPASSWD |

---

## Red en Linux (`victim` / `gw` / `parrot`)

| Comando | Para qué | Flags |
|---|---|---|
| `ip -br a` | IPs en formato resumido | `-br` brief; `a` = addr |
| `ip r` | Tabla de rutas | `r` = route |
| `ip neigh` | Caché ARP (IP ↔ MAC) | `neigh` = neighbours |
| `ip link set wlan0 down` | Baja una interfaz (necesario para renombrar o cambiar tipo) | `set` + `down` |
| `ip link set wlan0 name ap0` | Renombra la interfaz | requiere estar `down` |
| `ip addr add 10.10.10.10/24 dev enp0s8` | Asigna IP (no persiste) | `dev` interfaz destino |
| `ip route add default via 10.10.10.1` | Añade ruta por defecto | `via` = next hop |
| `ping -c2 10.10.10.1` | Prueba conectividad | `-c` número de paquetes |

---

## NetworkManager (`nmcli`)

| Comando | Para qué | Flags |
|---|---|---|
| `nmcli device status` | Estado de cada interfaz | — |
| `nmcli device set wlan0 managed no` | Impide que NM gestione una interfaz | `managed no` libera hostapd/aircrack |
| `nmcli -t -f NAME,DEVICE con show` | Lista perfiles | `-t` separador `:` (parseable); `-f` campos |
| `nmcli con add type ethernet ifname enp0s8 con-name lab-intnet ...` | Crea un perfil | `type`; `ifname`; `con-name` nombre del perfil |
| `ipv4.method manual` | IP estática | `manual` vs `auto` (DHCP) |
| `ipv4.addresses 10.10.10.20/24` | IP y máscara | — |
| `ipv4.gateway 10.10.10.1` | Puerta de enlace del perfil | vacío `""` = sin gateway |
| `ipv4.dns 10.10.10.1` | Servidor DNS | — |
| `ipv4.route-metric 100` | Prioridad de ruta (menor = preferida) | — |
| `ipv4.never-default yes` | No instalar ruta por defecto con este perfil | evita que el segmento de lab se lleve el tráfico a internet |
| `nmcli con up <perfil>` | Activa el perfil | `up` / `down` |
| `nmcli con modify <perfil> <propiedad> <valor>` | Cambia un perfil existente | — |

---

## `iw` (WiFi)

| Comando | Para qué | Flags |
|---|---|---|
| `iw dev` | Interfaces inalámbricas y su `phy` | — |
| `iw dev mon0 info` | Detalle de una interfaz | — |
| `iw dev mon0 set type monitor` | Pone la interfaz en modo monitor | requiere `down` antes |
| `iw dev mon0 set channel 6` | Fija el canal | debe coincidir con el AP |
| `iw dev sta0 link` | Estado de la asociación (BSSID, SSID, señal) | — |

---

## `hostapd` (`parrot`)

| Comando | Para qué | Flags |
|---|---|---|
| `sudo hostapd -dd ~/lab/hostapd-wpa2.conf` | Levanta el AP mostrando el log | `-d` debug (2 = más detalle); `-B` = daemon (segundo plano) |
| `sudo hostapd -B <conf>` | Lo mismo sin ocupar la terminal | `-B` background |

Directivas del `.conf`: `interface` (radio usada), `driver=nl80211`, `ssid`, `hw_mode=g` (2.4 GHz), `channel`, `wpa=2` (WPA2), `wpa_key_mgmt=WPA-PSK`, `wpa_passphrase`, `rsn_pairwise=CCMP`, `ieee80211w` (PMF: 0 off, 1 opcional, 2 obligatorio), `sae_password`, `ap_isolate=1`, `wps_state=0`, `macaddr_acl`.

---

## `wpa_supplicant` (`parrot`)

| Comando | Para qué | Flags |
|---|---|---|
| `sudo wpa_supplicant -i sta0 -c ~/lab/sta-wpa2.conf -B` | Conecta el cliente al AP | `-i` interfaz; `-c` config; `-B` background |
| `wpa_cli -i sta0 status` | Estado de la conexión | — |
| `wpa_cli -i sta0 reconfigure` | Recarga el config (fuerza reasociación) | — |

---

## Captura y cracking (`parrot`)

| Comando | Para qué | Flags |
|---|---|---|
| `sudo airodump-ng mon0 -c 6 --bssid <BSSID> -w ~/lab/wpa2` | Captura tramas y guarda `.cap` | `-c` canal; `--bssid` filtra un AP; `-w` prefijo de archivo |
| `sudo aireplay-ng --deauth 4 -a <BSSID> -c <MAC_STA> mon0` | Envía deauth para forzar reasociación | `--deauth N` cantidad; `-a` AP; `-c` cliente |
| `sudo aireplay-ng --arpreplay -b <BSSID> -h <MAC_STA> mon0` | Repite ARP para generar IVs (WEP) | `-b` BSSID; `-h` MAC de origen |
| `aircrack-ng cap-01.cap` | Verifica cuántos handshakes hay | — |
| `aircrack-ng -w lista.txt -b <BSSID> cap-01.cap` | Diccionario | `-w` wordlist; `-b` BSSID; `-a 1` fuerza WEP |
| `hcxpcapngtool -o hs.22000 cap-01.cap` | Convierte el `.cap` al formato 22000 | `-o` salida |
| `hashcat -b -m 22000` | Benchmark de la tasa H/s | `-b` benchmark; `-m` modo (22000 = WPA-PBKDF2) |
| `hashcat -m 22000 hs.22000 lista.txt -D 1 --status` | Diccionario en CPU | `-D 1` CPU; `--status` progreso; `--status-timer` segundos |
| `hashcat -m 22000 hs.22000 -a 3 ?l?l?l?l?l?l` | Máscara (fuerza bruta dirigida) | `-a 3` mask; `?l` minúscula, `?d` dígito, `?a` todo |
| `macchanger -m <MAC> sta1` | Falsifica la MAC | `-m` MAC concreta; requiere interfaz `down` |

---

## Gateway (`gw`)

| Comando | Para qué | Flags |
|---|---|---|
| `echo 'net.ipv4.ip_forward=1' \| sudo tee /etc/sysctl.d/99-lab.conf` | Habilita reenvío de paquetes | `tee` escribe con permisos; el archivo persiste al reiniciar |
| `sudo sysctl -p /etc/sysctl.d/99-lab.conf` | Aplica la configuración | `-p` lee el archivo |
| `sudo iptables -t nat -A POSTROUTING -o enp0s3 -j MASQUERADE` | NAT de salida | `-t nat` tabla; `-A` añade; `-o` interfaz de salida; `MASQUERADE` usa la IP de esa interfaz |
| `sudo iptables -A FORWARD -i enp0s8 -o enp0s3 -j ACCEPT` | Permite reenviar del lab a internet | `-i` entrada; `-o` salida |
| `... -m state --state RELATED,ESTABLISHED -j ACCEPT` | Permite el retorno | `-m state` módulo de estados |
| `sudo iptables -t nat -L POSTROUTING -n -v` | Lista reglas con contadores | `-L` listar; `-n` sin DNS; `-v` contadores |
| `sudo netfilter-persistent save` | Guarda las reglas para el arranque | guarda el estado actual: **después** de crearlas |

---

## Servicios (`systemctl`)

| Comando | Para qué | Flags |
|---|---|---|
| `systemctl is-active <servicio>` | Estado (`active`/`inactive`/`failed`) | — |
| `sudo systemctl restart <servicio>` | Reinicia | — |
| `sudo systemctl enable --now <servicio>` | Habilita al arranque **y** arranca ahora | `--now` |
| `sudo systemctl disable --now <servicio>` | Deshabilita y detiene | — |
| `sudo systemctl set-default multi-user.target` | Arranca sin entorno gráfico | `multi-user` = consola; `graphical` = con GUI |
| `sudo visudo -c` | Valida la sintaxis de `sudoers` | `-c` check; evita quedarte sin sudo |

---

## Varios

| Comando | Para qué | Flags |
|---|---|---|
| `sudo hostnamectl set-hostname lab-gw` | Cambia el nombre del equipo | — |
| `sha256sum archivo` | Hash de integridad de la evidencia | — |
| `script -q -c "comando" salida.log` | Registra una sesión completa | `-q` silencioso; `-c` comando |
| `sudo modprobe mac80211_hwsim radios=4` | Carga radios WiFi virtuales | `radios=N` cantidad de radios |
