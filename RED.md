# Diseño de red del laboratorio

Todo ocurre en `intnet-lab`, una red interna de VirtualBox sin salida a tu LAN. Nada de lo que
hagamos aquí puede alcanzar tu red doméstica ni tu tailnet.

## Topología

```
        VirtualBox (tu laptop)
        │
        ├─ parrot  (atacante + AP virtual)
        │     NIC1: NAT            → internet (solo para apt)
        │     NIC2: intnet-lab     → 10.10.10.10/24
        │     NIC3: filtro USB     → TL-WN821N (opcional)
        │
        ├─ lab-gw  (router + servicios del lab)
        │     NIC1: NAT            → 10.0.2.15 (default de VBox)
        │     NIC2: intnet-lab     → 10.10.10.1/24   ← gateway de la víctima
        │         nginx (HTTP + HTTPS), dnsmasq, DVWA
        │
        └─ lab-victim (víctima)
              NIC1: intnet-lab     → 10.10.10.20/24, gw 10.10.10.1
```

La NIC NAT del atacante es solo para instalar paquetes. **El ataque viaja siempre por `intnet-lab`.**

## Tabla de direcciones

| Elemento | Valor | Estado |
|---|---|---|
| Red interna (nombre exacto en VBox) | `intnet-lab` | pendiente de crear |
| Subred | `10.10.10.0/24` | fijo |
| Gateway / servidor | `10.10.10.1` (`lab-gw`) | pendiente |
| Atacante | `10.10.10.10` (`parrot`) | pendiente |
| Víctima | `10.10.10.20` (`lab-victim`) | pendiente |
| DNS del lab | `10.10.10.1` | pendiente |
| Dominio interno | `lab.local` | fijo |
| DVWA | `http://10.10.10.1/dvwa` | pendiente |
| Servicio TLS de prueba | `https://secure.lab.local` | pendiente |
| SSID del AP virtual (hwsim) | `lab-wifi` | pendiente |
| Contraseña del AP (débil, solo lab) | ________________ | la eliges tú |
| Contraseña endurecida | ________________ | la eliges tú |

## Nombres reales de las interfaces

Rellénalos tú; no los asumas, porque VBox cambia el orden según el modelo de tarjeta:

| VM | Interfaz | Nombre real (`ip -br a`) |
|---|---|---|
| parrot | NAT | __________ |
| parrot | intnet | __________ |
| parrot | radios hwsim | __________ |
| lab-gw | NAT | __________ |
| lab-gw | intnet | __________ |
| lab-victim | intnet | __________ |

## Reglas del diseño

1. **Nunca "Bridged Adapter"** para estas VMs. Bridged te conecta a la red real y ahí sí estarías atacando fuera de alcance.
2. **Promiscuous mode: "Allow All"** en la NIC `intnet-lab` del atacante. Sin eso no ves tráfico ajeno.
3. El nombre `intnet-lab` debe ser **idéntico, carácter por carácter**, en las tres VMs.
4. `lab-gw` hace NAT hacia su NIC NAT para que la víctima tenga internet simulado; eso además hace realista el rol de "router" que vas a atacar en el Ej.2.
5. El AP de hwsim vive dentro de `parrot` y no necesita estar conectado a `intnet-lab`. Son dos capas distintas: el Ej.1 demuestra el 802.11 y el Ej.2 el L2. Explícalo así en el informe.

## Verificación mínima antes de atacar

| Prueba | Resultado esperado |
|---|---|
| `ping 10.10.10.1` desde la víctima | responde |
| `ping 10.10.10.20` desde `lab-gw` | responde |
| `curl http://10.10.10.1/` desde la víctima | responde el servidor |
| `curl https://secure.lab.local` desde la víctima | error de certificado (aún no confías en la CA) |
| `ping 8.8.8.8` desde la víctima | responde (NAT del gateway) |
| Wireshark en el atacante, filtro `arp` | ve los ARP de la víctima |
