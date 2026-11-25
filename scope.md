# Alcance autorizado

> Documento de alcance del laboratorio. Se cita en el informe (sección «Alcance y metodología»)
> y sirve como prueba de que todo el trabajo ofensivo ocurrió sobre activos propios.

## Autorización

Yo, ______________________, declaro que todos los sistemas, redes y dispositivos sobre los que se
ejecutarán pruebas ofensivas en este proyecto son de mi propiedad o están bajo mi control directo,
y que cuento con autorización para realizar pruebas de seguridad sobre ellos en el contexto del
proyecto de la asignatura Seguridad Informática (Unidad 2, 2026-2).

## Activos en alcance

| Activo | Tipo | Propiedad | Uso en el proyecto |
|---|---|---|---|
| VM `parrot` | VirtualBox | propia | Atacante, AP virtual de laboratorio |
| VM `lab-gw` | VirtualBox | propia | Gateway y servicios del lab |
| VM `lab-victim` | VirtualBox | propia | Víctima |
| Red interna `intnet-lab` | Red virtual | propia | Segmento de ataque |
| Red inalámbrica `lab-wifi` (hwsim o router propio) | Red | propia | Ej.1 |
| DVWA | Aplicación local | propia (instalación local) | Ej.3 |
| TL-WN821N | Hardware | propio | Captura RF opcional |

## Fuera de alcance (prohibido)

- Cualquier red WiFi de terceros, incluida la de vecinos o la del edificio.
- La red doméstica de producción más allá del acceso del propio laboratorio.
- Dispositivos de la universidad, compañeros o familiares.
- Cualquier host en internet.
- La tailnet y el miniPC con Proxmox (no se usan en este proyecto).

## Reglas de ejecución

1. Los ataques de red se ejecutan **solo** dentro de `intnet-lab` o del SSID `lab-wifi` levantado por mí.
2. La captura pasiva con el adaptador externo se limita a mi propia red; no se guardan capturas de otras redes.
3. El deauth se dirige **únicamente** al BSSID de mi AP de laboratorio.
4. Ningún ataque se ejecuta sobre la interfaz conectada a la red de producción.
5. Si un comando podría alcanzar un objetivo fuera de esta lista, se detiene y se revisa el alcance.

## Nota sobre la detección

El AP de laboratorio se configura con potencias y canales propios y se apaga al terminar cada sesión.
No se realizan transmisiones continuas ni pruebas de disponibilidad sobre equipos de terceros.
