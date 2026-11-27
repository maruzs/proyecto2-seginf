# Conceptos para la defensa

> Formato: **concepto → definición corta → por qué importa en este proyecto**.
> Si puedes explicar cada línea con tus palabras, la defensa está ganada.
> Los flujos del final muestran cómo se conectan entre sí.

---

## 1. Criptografía básica

| Concepto | Definición | Dónde aparece |
|---|---|---|
| **Hash** | Función que convierte cualquier dato en una huella de tamaño fijo. Es de una sola vía: no se revierte. | Integridad en TLS, contraseñas, hashes de evidencia |
| **Función hash criptográfica** | Hash con resistencia a colisiones y preimagen (SHA-256, SHA-3). | Certificados, HKDF, firmas |
| **Colisión** | Dos entradas distintas con el mismo hash. | MD5 y SHA-1 están prohibidos por esto |
| **MD5 / SHA-1** | Hashes antiguos con colisiones prácticas (SHAttered, 2017). | Ej.3: DVWA guarda contraseñas en MD5 |
| **Salt** | Valor aleatorio único que se añade a cada contraseña antes de hashearla. | Evita tablas precalculadas y que dos usuarios iguales tengan el mismo hash |
| **KDF** | *Key Derivation Function*: hash lento y parametrizable pensado para contraseñas (PBKDF2, bcrypt, Argon2id). | Contraseñas Wi-Fi (PBKDF2) y de usuarios (Argon2id) |
| **Argon2id** | KDF con costo de memoria + iteraciones + paralelismo; resiste GPU y ASIC. | Fix de la vulnerabilidad de criptografía débil |
| **Cifrado simétrico** | Una sola clave para cifrar y descifrar (AES). Rápido, pero hay que compartir la clave. | AES-CCMP en WiFi, AES-GCM en TLS |
| **Cifrado asimétrico** | Par de claves: pública cifra/verifica, privada descifra/firma. Lento. | Intercambio de claves (ECDHE), certificados |
| **AEAD** | Cifrado que además autentica (AES-GCM, ChaCha20-Poly1305). Un bit alterado y la sesión falla. | TLS 1.3, WPA2/3 |
| **MAC** | Código de autenticación con clave: verifica integridad y origen, **no** cifra. | MIC del 4-way handshake |
| **Firma digital** | Hash del mensaje cifrado con la clave privada; se verifica con la pública. | Certificado del servidor TLS |
| **Forward secrecy (PFS)** | Cada sesión usa claves efímeras; robar la clave privada mañana no descifra el tráfico de ayer. | ECDHE en TLS 1.3, SAE en WPA3 |
| **Entropía** | Bits de aleatoriedad real de una clave. `lab12345` tiene ~30 bits; una de 12 caracteres mixtos, ~78. | Tabla de tiempos del Ej.1 |
| **Base64** | Codificación, **no** cifrado. Cualquiera lo decodifica. | Aparece en tokens y headers |

---

## 2. WiFi (802.11)

| Concepto | Definición | Dónde |
|---|---|---|
| **AP / STA** | Punto de acceso e *station* (cliente). | `ap0` y `sta0` |
| **Beacon** | Trama que el AP emite periódicamente anunciando SSID y capacidades. | Lo ve airodump |
| **Asociación** | Proceso por el que el cliente se une al AP. | Precede al handshake |
| **4-way handshake** | Intercambio de 4 mensajes que deriva y confirma las claves de sesión. | Lo que capturamos |
| **PMK** | Clave maestra derivada de la contraseña: `PBKDF2(HMAC-SHA1, passphrase, SSID, 4096, 256)`. | Por eso el ataque es offline |
| **PTK** | Clave de sesión derivada de PMK + ANonce + SNonce + MACs. | Cifra el tráfico de esa sesión |
| **ANonce / SNonce** | Números aleatorios del AP y del cliente. | Evitan reutilización |
| **MIC** | Prueba de que el cliente conoce la PMK. | Es lo que verifica el crackeo |
| **Deauth** | Trama que expulsa a un cliente; sin PMF es falsificable. | Fuerza la reasociación |
| **Monitor mode** | La tarjeta entrega **todas** las tramas 802.11, incluidas las de otros. | `mon0` |
| **Injection** | Capacidad de transmitir tramas arbitrarias. | Necesaria para deauth y ARP replay |
| **WEP** | RC4 con IV de 24 bits y CRC32. IV se repite → mismo keystream → se recupera la clave. | Roto en minutos con PTW |
| **WPA2-PSK** | Deriva PMK de la contraseña; el handshake permite probar candidatas offline. | Diccionario con hashcat |
| **PMKID** | Identificador que el AP puede enviar en el mensaje 1 y permite atacar sin cliente. | `hcxdumptool`, modo 22000 |
| **KRACK** | Reinstalación de claves en el 4-way handshake: fuerza reutilizar nonce y descifra tráfico. | Debilidad estructural de WPA2 |
| **WPA3-SAE** | *Simultaneous Authentication of Equals*: PAKE que da forward secrecy por intento. | No hay diccionario offline |
| **Dragonblood** | Familia de fallos de SAE por canales laterales y downgrade a modo transición. | Matiz honesto en el informe |
| **PMF (802.11w)** | Protege tramas de gestión (deauth/disassoc) con MIC. Obligatorio en WPA3. | Hace fallar el deauth |
| **WPS** | Asociación con PIN de 8 dígitos; susceptible a Pixie Dust y fuerza bruta. | Contramedida: desactivarlo |
| **`ap_isolate`** | El AP no reenvía tráfico unicast entre clientes. | Rompe el ARP spoofing del Ej.2 |
| **Filtrado MAC** | Lista de MAC permitidas. **No** es seguridad: la MAC se falsifica. | Se demuestra el bypass |

---

## 3. Red y MITM

| Concepto | Definición | Dónde |
|---|---|---|
| **ARP** | Protocolo que traduce IP → MAC dentro de la LAN. Sin autenticación. | Base del ataque |
| **ARP spoofing** | Enviar ARP falsos para que la víctima asocie la IP del gateway a la MAC del atacante. | Bettercap |
| **Gratuitous ARP** | ARP no solicitado que actualiza la caché de los demás. | Lo que envía el atacante |
| **Gateway** | Puerta de enlace: el router por el que sale el tráfico. | `10.10.10.1` |
| **MITM** | Atacante en medio: reenvía para no cortar la conexión y poder leer. | Ej.2 |
| **DNS spoofing** | Responder DNS falsos para redirigir a un sitio propio. | dnsmasq/bettercap |
| **TLS handshake** | Negociación de algoritmos, intercambio de claves y validación del certificado. | Wireshark |
| **Certificado** | Documento firmado por una CA que liga un nombre a una clave pública. | Aviso del navegador |
| **CA** | Autoridad de certificación; su clave pública está en el almacén de confianza del cliente. | Certificado autofirmado no está |
| **HSTS** | Header que obliga al navegador a usar HTTPS por un tiempo; con `preload` viene de fábrica. | Frustra SSL stripping |
| **SSL stripping** | Convertir HTTPS en HTTP en el camino. Falla con HSTS ya visto. | Demostración |
| **Downgrade** | Forzar versiones o algoritmos débiles. | TLS 1.0, WPA2 en modo transición |
| **Pinning** | La app solo acepta un certificado/clave concreta. | Defensa extra del cliente |
| **Confidencialidad vs integridad** | TLS da ambas; un hash solo da integridad. | Pregunta clásica |

---

## 4. Desarrollo web (OWASP)

| Concepto | Definición | Dónde |
|---|---|---|
| **OWASP Top 10** | Lista de las categorías de riesgo web más relevantes (2021). | Clasificación de hallazgos |
| **CWE** | Catálogo de debilidades concretas (CWE-89 SQLi, CWE-79 XSS…). | Cada hallazgo |
| **SQL Injection** | Datos del usuario interpretados como código SQL. | `' OR 1=1 --` |
| **Consulta parametrizada** | El motor recibe código y datos por canales separados; el dato nunca se interpreta. | Fix real de SQLi |
| **XSS** | Inyectar JavaScript que se ejecuta en el navegador de otro usuario. | Reflejado y almacenado |
| **Escape de salida** | Codificar según el contexto (HTML, atributo, JS). Neutraliza, no borra. | `htmlspecialchars(ENT_QUOTES)` |
| **Validar vs escapar** | Validar en entrada es higiene; escapar en salida es la defensa. | Pregunta típica |
| **IDOR** | Acceder a objetos de otro usuario cambiando un ID. | CWE-639 |
| **Control de acceso a nivel de objeto** | El servidor verifica que el recurso pertenece al usuario. | Fix de IDOR |
| **CSRF** | Forzar al navegador autenticado a enviar una petición no deseada. | Token + SameSite |
| **Broken Authentication** | Sesiones o credenciales mal gestionadas. | Fuerza bruta, fijación de sesión |
| **Security Misconfiguration** | Defaults inseguros: `setup.php`, errores verbosos, directorios listables. | A05 |
| **Secretos en el código** | Credenciales en el repo; deben ir en variables de entorno o gestor de secretos. | Recomendación |

---

## 5. Informe y método

| Concepto | Definición | Dónde |
|---|---|---|
| **PTES / OWASP OTG** | Metodologías de pentest por fases. | Estructura del informe |
| **CVSS 3.1** | Puntaje 0–10 con vector: AV, AC, PR, UI, S, C, I, A. | Severidad de cada hallazgo |
| **Severidad cualitativa** | Crítica ≥9,0 · Alta 7,0–8,9 · Media 4,0–6,9 · Baja <4,0. | Tabla de hallazgos |
| **Hallazgo vs recomendación** | Hallazgo = lo que está mal y su evidencia; recomendación = qué hacer. | No mezclarlos |
| **MITRE ATT&CK** | Catálogo de tácticas/técnicas adversarias. | T1557, T1110, T1040, T1190 |
| **Alcance** | Qué activos y qué está prohibido. | `scope.md` |

---

## 6. Flujos: cómo se conectan

**WiFi**
```
contraseña + SSID → PBKDF2(4096) → PMK → 4-way handshake (ANonce, SNonce, MACs)
                                     → PTK → AES-CCMP → tramas cifradas
```
El atacante captura el handshake y **prueba candidatas offline**: por cada una calcula PMK → PTK → MIC y compara. Con SAE ese cálculo no sirve porque cada intento usa un secreto efímero.

**Contraseñas de usuarios**
```
contraseña → hash + salt → KDF lento (Argon2id) → hash almacenado
```
Sin salt: tablas precalculadas. Con hash rápido: GPU prueba miles de millones por segundo. Con Argon2id: cada intento cuesta memoria y tiempo.

**TLS**
```
cliente → server: ClientHello (suites, SNI)
server → cliente: certificado (firma de CA) + params ECDHE
ambos → derivan claves simétricas efímeras → AES-GCM
```
Si el atacante se pone en medio con un certificado propio, el cliente lo rechaza porque la CA no es de confianza. Si intenta degradar a HTTP, HSTS lo impide.

**MITM en la LAN**
```
ARP spoof → la víctima manda el tráfico al atacante → atacante reenvía (ip_forward)
si HTTP  → credenciales legibles
si HTTPS → solo metadatos; el contenido sigue cifrado
```

---

## 7. Respuestas de una línea (autoevaluación)

1. ¿Hash o cifrado para guardar contraseñas? → Hash lento con salt (Argon2id).
2. ¿Por qué el ataque WPA2 es offline? → El handshake da material verificable sin tocar el AP.
3. ¿Por qué WPA3 no se puede atacar offline? → SAE deriva una clave distinta por intento.
4. ¿Qué rompe `ap_isolate`? → El ARP spoofing, porque el AP no reenvía entre clientes.
5. ¿Qué impide leer el HTTPS interceptado? → Claves efímeras + AEAD; sin la clave no hay descifrado.
6. ¿Qué limitación tiene HSTS? → El primer acceso, antes de haber visto el header.
7. ¿Qué diferencia hay entre hash y MAC? → El hash no lleva clave; el MAC sí.
8. ¿Por qué MD5 no sirve para integridad? → Colisiones prácticas.
