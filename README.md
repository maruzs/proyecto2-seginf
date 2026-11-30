# Auditoría y hardening: red inalámbrica, MITM y seguridad web

**Proyecto Unidad 2 — Seguridad Informática 2026-2**
Mariano Muñoz · Universidad de Talca

Auditoría de seguridad sobre un laboratorio propio y aislado, en tres frentes: una red
inalámbrica levantada con hostapd, un ataque Man-in-the-Middle con su defensa en TLS, y la
auditoría de una aplicación web deliberadamente vulnerable con su remediación en código.

## Entregables

| Qué | Dónde |
|---|---|
| **Informe técnico** (4 páginas, CVSS y ATT&CK) | [`04-informe/informe.pdf`](04-informe/informe.pdf) |
| **Evidencia** (capturas, pcaps y tabla de tiempos) | [`evidencias/`](evidencias/) |
| **Índice de evidencia** con identificadores | [`evidencias/registro_evidencia.md`](evidencias/registro_evidencia.md) |
| **Video demostrativo** | [youtu.be/BLvZiNN76CE](https://youtu.be/BLvZiNN76CE) |

## Estructura del repositorio

```
.
├── 01-wifi/            Configuraciones de hostapd/wpa_supplicant, scripts y capturas
├── 02-mitm/            Sitio HTTP/HTTPS, certificado, dnsmasq y capturas del ataque
├── 03-web/app/         DVWA: estado vulnerable y una corrección por commit
├── 04-informe/         Informe de auditoría en PDF
├── evidencias/         Capturas por ejercicio e índice con hashes
├── scripts_ejercicios/ Scripts ordenados por ejercicio y máquina, con parámetros explicados
└── setup.md            Construcción del laboratorio (VMs, redes, acceso)
```

## Cómo se reproduce

1. [`setup.md`](setup.md) describe el laboratorio: máquinas virtuales, red interna y acceso.
2. [`scripts_ejercicios/README.md`](scripts_ejercicios/README.md) indica el orden de ejecución
   de cada ejercicio y la máquina donde corre cada script.

Cada script lleva en su cabecera la máquina, el orden, los prerrequisitos y el resultado
esperado. Los scripts no reemplazan la explicación: cada comando tiene sus parámetros
comentados.

## Ejercicio 3: antes y después

El estado vulnerable de la aplicación está en el commit `e531814`. Cada remediación es un
commit independiente:

| Vulnerabilidad | Corrección | Commit |
|---|---|---|
| Inyección SQL | consulta parametrizada | `989894f` |
| XSS reflejado | escape de salida | `8db4f67` |
| XSS almacenado | escape en el renderizado | `f376542` |
| Inyección de comandos | validación y `escapeshellarg` | `61c75cc` |
| IDOR / autorización | comprobación de rol en el servidor | `0d587ce` |

La verificación posterior a las correcciones está en `evidencias/ej3/E3-08-verificacion-post-fix.png`.

## Alcance y ética

Todas las pruebas se ejecutaron sobre activos propios: máquinas virtuales en una red interna
aislada de VirtualBox y un punto de acceso levantado sobre radios virtuales. No se atacó
ninguna red ni dispositivo de terceros.
