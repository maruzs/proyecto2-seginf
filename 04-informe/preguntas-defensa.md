# Banco de preguntas de defensa

> No incluye respuestas: las escribes tú en `bitacora/`. Para cada pregunta anota 3–5 líneas con
> tus palabras y la evidencia de tu propio laboratorio. Si no puedes, ese es el tema a estudiar.

## Ejercicio 1 — Red inalámbrica

| # | Pregunta | Qué debe cubrir tu respuesta |
|---|---|---|
| 1 | ¿Qué es el 4-way handshake y qué se deriva en cada mensaje? | PMK, PTK, ANonce/SNonce, MIC, GTK |
| 2 | ¿Por qué el ataque de diccionario contra WPA2 es offline? | El handshake da material verificable sin tocar el AP |
| 3 | ¿Por qué WEP es trivialmente vulnerable? | RC4, IV 24 bits, colisiones, IVs débiles, FMS/PTW |
| 4 | ¿Qué es KRACK exactamente? | Reinstalación de clave, nonce reuse, CVE-2017-13077 y familia |
| 5 | ¿Cómo mitiga WPA3 el ataque de diccionario offline? | SAE/Dragonfly, forward secrecy por intento |
| 6 | ¿Qué es Dragonblood y qué riesgo tiene SAE? | Fugas por temporización/cache, downgrade a transición |
| 7 | ¿Por qué el modo transición debilita WPA3? | Permite capturar y atacar el handshake WPA2 |
| 8 | ¿Qué aporta PMF (802.11w)? | Protege deauth/disassoc y por qué eso importa |
| 9 | ¿Diferencia entre PMKID y handshake para cracking? | PMKID no requiere cliente; formato 22000 |
| 10 | ¿Qué mide realmente tu tabla de tiempos? | Tasa H/s, espacio de claves, entropía, no “tarda mucho” |
| 11 | ¿Por qué el filtrado MAC no es control de acceso? | MAC falsificable, `macchanger` |
| 12 | ¿Cómo demuestras que `ap_isolate` funciona? | Ping cliente-cliente falla / ARP spoof muere |
| 13 | ¿Por qué usaste radios virtuales y no hardware? | Enunciado lo permite, reproducibilidad, sin interferencia |
| 14 | ¿Qué diferencia hay entre monitor mode y promiscuous mode? | 802.11 completo vs. Ethernet; radiotap |
| 15 | ¿Por qué el deauth es “controlado” en tu laboratorio? | Solo tu BSSID, sin terceros, apagado al terminar |

## Ejercicio 2 — MITM y criptografía

| # | Pregunta | Qué debe cubrir tu respuesta |
|---|---|---|
| 16 | ¿Cómo funciona ARP spoofing paso a paso? | Gratuitous ARP, caché, por qué no se nota |
| 17 | ¿Cómo detectarías un ARP spoof siendo el administrador? | ARP estático, DHCP snooping, DAI, monitoreo |
| 18 | ¿Qué es DNS spoofing y qué habilita? | Redirección a sitio propio, phishing |
| 19 | Si el tráfico sigue pasando por ti, ¿por qué no puedes leerlo? | TLS, claves efímeras, MAC de integridad |
| 20 | ¿Qué es SSL stripping y cómo lo frustra HSTS? | Redirección 302→HTTP, header, preload, primer acceso |
| 21 | ¿Qué límite tiene HSTS? | Primer acceso sin header, subdominios, borrado de estado |
| 22 | ¿Qué pasa con un certificado autofirmado? | Alerta, y por qué el atacante necesita una CA confiada |
| 23 | Distingue hash, simétrico y asimétrico con tu handshake | SHA-256/HKDF, AES-GCM, X25519/firma |
| 24 | ¿Por qué MD5/SHA-1 están fuera de TLS? | Colisiones prácticas, SHAttered, desconfianza de clientes |
| 25 | ¿Qué es forward secrecy y qué ataque evita? | Claves efímeras vs. captura + robo de clave privada |
| 26 | ¿Qué cambió entre TLS 1.2 y 1.3? | Suites, ECDHE obligatorio, 0-RTT y sus riesgos |
| 27 | ¿Qué valida exactamente el cliente al confiar en un certificado? | Cadena, nombre, vigencia, revocación |
| 28 | ¿Cómo demuestras que no puede modificarse sin detección? | AEAD/MAC, cualquier cambio rompe la sesión |

## Ejercicio 3 — Desarrollo seguro

| # | Pregunta | Qué debe cubrir tu respuesta |
|---|---|---|
| 29 | ¿Por qué una consulta parametrizada cierra la SQLi? | Separación código/datos, no escapado |
| 30 | Validar en entrada vs. escapar en salida | Contexto de salida, por qué escapar es la defensa |
| 31 | ¿Por qué `ENT_QUOTES` y no `strip_tags`? | Eliminar ≠ neutralizar; atributos |
| 32 | ¿Qué es IDOR y cuál es el fix correcto? | Comprobación de propiedad en servidor |
| 33 | ¿Por qué Argon2id y qué parámetros importan? | Memoria, iteraciones, paralelismo |
| 34 | ¿Cómo migras hashes MD5 existentes? | Rehash al login, `password_needs_rehash` |
| 35 | ¿Qué es CSRF y qué lo mitiga? | Token, SameSite, verificación de origen |
| 36 | ¿Por qué el token CSRF no se resuelve con HTTPS? | Confunde confidencialidad con autorización |
| 37 | ¿Cómo verificas que el fix es real y no cosmético? | Variante de payload + revisión del diff |
| 38 | ¿Por qué no basta con el `security level` en high? | No es cambio de código; no hay diff |
| 39 | ¿Qué es SSDLC y dónde encajan estos fixes? | Fases, análisis estático, revisión, pruebas |
| 40 | Cómo asignaste CVSS | Vector, métricas base, justificación |

## Ejercicio 4 — Informe y método

| # | Pregunta | Qué debe cubrir tu respuesta |
|---|---|---|
| 41 | ¿Qué diferencia hay entre hallazgo y recomendación? | Evidencia vs. acción |
| 42 | ¿Cómo priorizaste las recomendaciones? | Riesgo × esfuerzo, dependencias |
| 43 | ¿Por qué ese mapeo ATT&CK y no otro? | Técnica observable en la evidencia |
| 44 | ¿Qué limitaciones tiene tu auditoría? | Alcance, radios virtuales, tiempo, una sola app |
| 45 | ¿Qué harías con dos semanas más? | Plan de madurez, no lista de deseos |

## Modificaciones en vivo que puede pedir el profesor

El enunciado las anuncia explícitamente. Practica cada una **sin mirar apuntes**:

| Cambio pedido | Qué debes poder hacer |
|---|---|
| Modificar el mecanismo de hardening de red | Cambiar una contramedida por otra y explicar el efecto |
| Cambiar el algoritmo o modo de cifrado del Ej.2 | Forzar otra suite/cifrado y explicar qué se gana y se pierde |
| Agregar una nueva vulnerabilidad OWASP a explotar y remediar | Tener 2 candidatas en reserva (V-07, V-08) con su fix listo |
| Ajustar el alcance o profundidad del informe | Reordenar secciones y justificar recortes |

## Rutina de estudio recomendada

1. Una pregunta por tarjeta; respondes en voz alta en 60 segundos.
2. Si dudas, vuelves a la bitácora del bloque, no a internet.
3. Al final, simulacro completo: 45 minutos, 20 preguntas al azar, sin material.
