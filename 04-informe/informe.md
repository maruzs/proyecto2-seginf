# Informe técnico de auditoría — esqueleto

**Máximo 6 páginas.** Presupuesto de espacio sugerido; si te pasas, recortas el detalle técnico,
nunca el resumen ejecutivo ni las recomendaciones.

| Sección | Extensión | Qué debe lograr |
|---|---|---|
| 1. Resumen ejecutivo | 0,5 pág | Que un no técnico entienda riesgo y estado |
| 2. Alcance y metodología | 0,75 pág | Qué activos propios, qué herramientas, qué estándar |
| 3. Hallazgos | 3 pág | Descripción, severidad, evidencia, reproducción |
| 4. Mapeo ATT&CK | 0,5 pág | Técnicas usadas ↔ hallazgos |
| 5. Recomendaciones | 0,5 pág | Priorizadas, separando corregido y pendiente |
| Anexos | 0,5 pág | Enlaces al repo, manifiesto de evidencia |

## 1. Resumen ejecutivo

- Qué se evaluó, en una frase (red inalámbrica de laboratorio, segmento de red y aplicación web).
- Los 3 riesgos más relevantes, en lenguaje de negocio: qué permitirían y a quién afectaría.
- Cuántos hallazgos: total, críticos/altos, corregidos y pendientes.
- Frase de cierre con la recomendación principal.

Sin jerga, sin comandos, sin tablas. Tres párrafos como máximo.

## 2. Alcance y metodología

- Activos evaluados y su carácter propio (referencia a `scope.md`).
- Fuera de alcance: red de producción, terceros, tailnet.
- Metodología: PTES / OWASP Testing Guide; fases (reconocimiento, explotación controlada, remediación, verificación).
- Herramientas, agrupadas por fase, no una lista suelta.
- Limitaciones: radios virtuales, tiempo, ausencia de hardware RF real (o mención de la captura complementaria).

## 3. Hallazgos

Un hallazgo por bloque, con esta estructura fija:

### H-xx — <título>

| Campo | Valor |
|---|---|
| Severidad | Crítica / Alta / Media / Baja |
| CVSS | 3.1: `vector` → puntaje |
| OWASP Top 10 | A0x |
| CWE | CWE-xxx |
| ATT&CK | Txxxx |
| Estado | Corregido / Pendiente |

**Descripción.** Qué es y dónde vive.

**Causa raíz.** La línea o configuración concreta.

**Evidencia.** Captura, pcap, hash del archivo, ruta en el repo.

**Reproducción.** 3–5 pasos numerados, reproducibles por un tercero.

**Impacto.** Qué consigue el atacante y qué pierde la organización.

**Remediación.** Aplicada o recomendada; si está aplicada, referencia al commit.

## 4. Mapeo ATT&CK

| Técnica | ID | Dónde se usó | Hallazgo |
|---|---|---|---|
| Adversary-in-the-Middle | T1557 | ARP/DNS spoofing | H-0x |
| Brute Force | T1110 | Diccionario WPA2 | H-0x |
| Network Sniffing | T1040 | Captura de credenciales | H-0x |
| Exploit Public-Facing Application | T1190 | DVWA | H-0x |
| Valid Accounts | T1078 | Credenciales capturadas | H-0x |

## 5. Recomendaciones priorizadas

| Prioridad | Acción | Estado | Esfuerzo |
|---|---|---|---|
| 1 | | Corregido (commit) | |
| 2 | | Pendiente | |
| 3 | | Pendiente | |

Separar explícitamente **ya corregido en el Ej.3** de **pendiente**, como pide el enunciado.

## Anexos

- Repositorio: <URL>
- Manifiesto de evidencia: `evidencias/MANIFEST.md`
- Bitácoras: `bitacora/`
