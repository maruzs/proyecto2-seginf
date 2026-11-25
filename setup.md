# Fase 0 — Preparación del laboratorio (antes de cualquier ataque)

Objetivo: que cuando arranque el Ej.1 no tengas que crear VMs, instalar paquetes ni pelear con
redes. Todo lo de abajo se hace **una vez** y queda en snapshots.

Tiempo estimado: 1,5–2 h (la instalación de Debian es lo que más tarda).

---

## 0.1 Host (Arch) — 10 min

| Verificación | Comando | Esperado |
|---|---|---|
| VirtualBox operativo | `ls -l /dev/vboxdrv` | existe el nodo |
| VMs registradas | `VBoxManage list vms` | Parrot y DC-1 |
| Extension Pack | `VBoxManage list extpacks` | 7.2.22 instalado (USB 2.0/3.0) |
| Módulos del kernel | `lsmod \| grep vbox` | `vboxdrv`, `vboxnetflt`, `vboxnetadp` |
| Espacio libre | `df -h /home` | ≥ 60 GB |
| Grupo USB | `groups \| grep vboxusers` | si falta: `sudo gpasswd -a $USER vboxusers` y vuelve a iniciar sesión |

**No actualices Arch hoy.** Un upgrade de kernel obliga a recompilar DKMS y puede romper el
laboratorio el mismo día. Si actualizas por otra razón: `sudo dkms autoinstall && sudo modprobe vboxdrv`.

---

## 0.2 Configuración global de VirtualBox — 5 min

- Archivo → Preferencias → General: deja la carpeta de máquinas por defecto.
- No actives «Nested VT-x/AMD-V» en ninguna VM: no lo necesitas y resta rendimiento.
- Extension Pack ya instalado: no lo toques.

---

## 0.3 VM `parrot` (atacante) — 10 min

Apágalo antes de cambiar hardware. Configuración → Sistema / Pantalla / Red:

| Ajuste | Valor |
|---|---|
| RAM | 6144 MB (mínimo 4096) |
| CPU | 4 |
| Pantalla | VMSVGA, 128 MB, aceleración 3D desactivada |
| Audio | desactivado |
| Adaptador 1 | NAT |
| Adaptador 2 | **Red interna** → `intnet-lab` · promiscuo: **Permitir todo** |
| Controlador USB | xHCI (necesario solo si conectas el TL-WN821N) |
| Portapapeles | bidireccional |
| Arrastrar y soltar | desactivado |

Luego, con la VM apagada:

```bash
VBoxManage snapshot "Parrot OS 7.3 KDE Security Edition" take pre-lab
```

Dentro de Parrot, verifica que las Guest Additions funcionan:

```bash
lsmod | grep vboxguest
```

Si no aparecen: `sudo apt install virtualbox-guest-utils virtualbox-guest-x11` y reinicia la VM.

---

## 0.4 VM `lab-victim` (Debian) — 30–40 min

Nueva → nombre `lab-victim`, tipo **Debian (64-bit)**, RAM 2048, CPU 2, disco 20 GB VDI dinámico.
Antes de instalar, en Red: Adaptador 1 = NAT, Adaptador 2 = Red interna `intnet-lab` (promiscuo
«Denegar» está bien para la víctima).

Instalación:
- Sin entorno gráfico.
- Marca solo **SSH server** y **standard system utilities**.
- Hostname `lab-victim`, usuario `lab`, contraseña que recuerdes.

Después de instalar, dentro de la VM:

```bash
ip -br a                      # identifica NAT (10.0.2.15) e intnet (sin IP)
sudo nano /etc/network/interfaces
```

Añade la interfaz interna (ajusta el nombre real):

```
auto enp0s8
iface enp0s8 inet static
    address 10.10.10.20/24
    gateway 10.10.10.1
    dns-nameservers 10.10.10.1
```

```bash
sudo systemctl restart networking
ping -c2 10.10.10.1           # fallará hasta que exista lab-gw: es normal
```

Snapshot: `pre-lab-victim`.

---

## 0.5 VM `lab-gw` (router del lab) — 20 min + instalación

Clona `lab-victim` (apagada): clic derecho → Clonar → `lab-gw` → **Reinicializar MAC** → clon completo.
Luego baja RAM a 1024 MB y CPU a 1.

Dentro de `lab-gw`:

1. Cambia hostname a `lab-gw`.
2. Cambia la IP de la interfaz interna a `10.10.10.1/24` **sin gateway** (su salida es la NAT).
3. Activa forwarding y NAT:

```bash
echo 'net.ipv4.ip_forward=1' | sudo tee /etc/sysctl.d/99-lab.conf
sudo sysctl -p /etc/sysctl.d/99-lab.conf
sudo apt install -y iptables
sudo iptables -t nat -A POSTROUTING -o enp0s3 -j MASQUERADE
sudo iptables -A FORWARD -i enp0s8 -o enp0s3 -j ACCEPT
sudo iptables -A FORWARD -i enp0s3 -o enp0s8 -m state --state RELATED,ESTABLISHED -j ACCEPT
```

4. Instala de una vez todo lo que usarás después (ahorra tiempo en B2/B3):

```bash
sudo apt install -y nginx dnsmasq mariadb-server php php-fpm php-mysql php-gd php-curl \
                    php-mbstring php-xml git curl openssl
```

5. Verifica desde la víctima: `ping -c2 10.10.10.1` y `ping -c2 8.8.8.8`.

Snapshot: `pre-lab-gw`.

---

## 0.6 Red interna — 5 min

| Prueba | Esperado |
|---|---|
| `ping 10.10.10.1` desde la víctima | responde |
| `ping 10.10.10.20` desde lab-gw | responde |
| `ping 8.8.8.8` desde la víctima | responde (NAT del gateway) |
| Añadir IP `10.10.10.10/24` en la NIC intnet de Parrot y `ping 10.10.10.20` | responde |

El nombre `intnet-lab` debe ser idéntico en las tres VMs. Un espacio o mayúscula distinta y no hay red.

---

## 0.7 Repo compartido — 5 min

Con las VMs apagadas: `parrot` → Configuración → Carpetas compartidas → añadir:
- Ruta: `/home/maruzs/Desktop/Uni-2026-2/Seguridad_Informatica/Proyecto2SegInf/lab`
- Nombre: `lab`
- Montaje automático: sí

Dentro de Parrot:

```bash
sudo mkdir -p /mnt/lab
sudo mount -t vboxsf lab /mnt/lab
ls /mnt/lab           # debe mostrar README.md, plan-8h.md, etc.
```

Si el montaje falla, plan B: reenvío de puertos NAT (Configuración → Red → Avanzado → Reenvío de
puertos, SSH 2222→22) y `scp`/`rsync` desde el host.

---

## 0.8 Herramientas en Parrot — 10 min

Comprueba una por una. Parrot Security Edition trae casi todo:

```bash
for t in aircrack-ng airmon-ng airodump-ng aireplay-ng hostapd wpa_supplicant wpa_cli \
         hcxdumptool hcxpcapngtool hashcat bettercap ettercap tshark wireshark openssl \
         iw macchanger git; do
  printf '%-16s %s\n' "$t" "$(command -v $t || echo FALTA)"
done
```

Si falta algo: `sudo apt install <paquete>` (no `apt upgrade`). Notas:
- `hcxpcapngtool` viene en `hcxtools`.
- `bettercap` puede no estar: `ettercap` y `dsniff` cubren lo mismo.
- Verifica que `wpa_supplicant` soporte SAE: `wpa_supplicant -v` debe ser ≥ 2.9.

---

## 0.9 DVWA adelantado — 10 min

En `lab-gw`, para no perder tiempo en B3:

```bash
sudo git clone https://github.com/digininja/DVWA /var/www/html/dvwa
sudo chown -R www-data:www-data /var/www/html/dvwa
```

No lo configures todavía: eso es parte de B3 y necesitas entenderlo.

---

## 0.10 Convención de snapshots

| Nombre | Cuándo |
|---|---|
| `pre-lab` | Parrot limpio, antes de cualquier cambio |
| `pre-lab-victim` / `pre-lab-gw` | Tras instalar y configurar red |
| `pre-wifi` | Antes de cargar hwsim |
| `post-wifi` | Ej.1 cerrado |
| `pre-mitm` / `post-mitm` | Alrededor del Ej.2 |
| `pre-web` / `post-web` | Alrededor del Ej.3 |

Regla: snapshot **antes** de cada bloque, no después. Si algo se rompe, restauras y sigues sin
perder la tarde.

---

## Checklist final: no empieces el Ej.1 hasta que todo esté ✅

- [ ] `/dev/vboxdrv` existe y `VBoxManage list vms` funciona
- [ ] Parrot con 6 GB, 4 CPU y Adaptador 2 en `intnet-lab` (promiscuo «Permitir todo»)
- [ ] Snapshot `pre-lab` de Parrot
- [ ] `lab-victim` instalada, IP `10.10.10.20`, snapshot `pre-lab-victim`
- [ ] `lab-gw` clonado, IP `10.10.10.1`, NAT funcionando, snapshot `pre-lab-gw`
- [ ] Ping gateway ↔ víctima ↔ atacante funcionando
- [ ] `/mnt/lab` montado en Parrot y escribible
- [ ] Herramientas verificadas (ninguna en FALTA)
- [ ] DVWA clonado en `lab-gw`
- [ ] `RED.md` con los nombres reales de interfaz
- [ ] Reloj de las tres VMs razonablemente sincronizado (importa para la evidencia)
