# Conceptos del proyecto (lista completa, de lo básico a lo específico)

## 1. Redes y direccionamiento

- **IP** → Dirección lógica de un equipo en una red; cambia según la red.
- **MAC** → Dirección física de 48 bits grabada en la tarjeta; no cambia (aunque se falsifica).
- **Subred / máscara** → Rango de IPs que se ven directamente sin pasar por un router.
- **Gateway** → Puerta de salida: el router al que le mando lo que no es de mi subred.
- **DNS** → Traduce nombres a IPs; no tiene autenticación, cualquiera puede responder.
- **ARP** → Traduce IP a MAC dentro de la LAN; tampoco tiene autenticación.
- **Broadcast** → Dirección que llega a todos los equipos del segmento (la usa ARP).
- **Capa 2 vs capa 3** → L2 mueve tramas con MAC dentro de la LAN; L3 mueve paquetes con IP entre redes.
- **NAT** → Traduce IPs privadas a una pública al salir; guarda la traducción para la vuelta.
- **MASQUERADE** → NAT dinámico que usa la IP de la interfaz de salida.
- **Puerto** → Número que identifica el servicio (80 HTTP, 443 HTTPS, 22 SSH, 53 DNS).
- **TCP vs UDP** → TCP garantiza orden y entrega; UDP no (DNS usa UDP).
- **DHCP** → Entrega IP, máscara, gateway y DNS automáticamente.
- **Promiscuo** → Modo en que la tarjeta entrega también el tráfico que no es para ella.

## 2. WiFi (802.11)

- **AP** → Punto de acceso: la radio que da la red.
- **STA** → Cliente que se conecta al AP.
- **SSID** → Nombre de la red.
- **BSSID** → MAC del AP; identifica la red de forma única.
- **Canal** → Frecuencia concreta dentro de la banda; AP y monitor deben coincidir.
- **Beacon** → Trama que el AP emite periódicamente anunciando la red.
- **Asociación** → Proceso por el que el cliente se une al AP.
- **4-way handshake** → Cuatro mensajes que derivan y confirman las claves de sesión.
- **PMK** → Clave maestra derivada de la contraseña: PBKDF2(contraseña, SSID, 4096).
- **PTK** → Clave de sesión derivada de PMK + nonces + MACs; cifra el tráfico.
- **Nonce** → Número aleatorio de un solo uso que evita repetir claves.
- **MIC** → Prueba de integridad con clave; es lo que se verifica al crackear.
- **Deauth** → Trama que expulsa a un cliente; sin PMF es falsificable.
- **Monitor mode** → La radio entrega todas las tramas del canal, no solo las suyas.
- **Injection** → Capacidad de transmitir tramas arbitrarias (necesaria para deauth).
- **WEP** → RC4 con IV de 24 bits; al repetirse el IV se repite el cifrado y cae.
- **WPA2-PSK** → Deriva PMK de la contraseña; handshake permite ataque offline.
- **KRACK** → Reinstalación de claves en el handshake → reutilización de nonce.
- **PMKID** → Identificador que permite atacar sin cliente conectado.
- **WPA3-SAE** → Intercambio autenticado por contraseña; clave distinta por intento.
- **Dragonblood** → Fallos de SAE por canales laterales y downgrade a transición.
- **Modo transición** → AP que acepta WPA3 y WPA2; el cliente WPA2 devuelve la debilidad.
- **PMF (802.11w)** → Autentica las tramas de gestión; el deauth falso se descarta.
- **WPS** → Asociación con PIN de 8 dígitos; atacable, hay que desactivarlo.
- **`ap_isolate`** → El AP no reenvía tráfico entre clientes; mata el MITM lateral.
- **Filtrado MAC** → Lista de permitidas; no es seguridad porque la MAC se falsifica.

## 3. Criptografía

- **Hash** → Huella de tamaño fijo, de una sola vía; no cifra y no lleva clave.
- **Colisión** → Dos entradas con el mismo hash; rompe la integridad.
- **MD5 / SHA-1** → Hashes con colisiones prácticas; prohibidos en TLS.
- **Salt** → Valor único por contraseña que se añade antes de hashear.
- **KDF** → Hash lento y parametrizable para contraseñas (PBKDF2, bcrypt, Argon2id).
- **Argon2id** → KDF con costo de memoria; resiste GPU y ASIC.
- **Cifrado simétrico** → Una sola clave para cifrar y descifrar (AES); rápido.
- **Cifrado asimétrico** → Par de claves público/privado; lento, resuelve el intercambio.
- **AEAD** → Cifra y autentica a la vez (AES-GCM, ChaCha20-Poly1305).
- **MAC / HMAC** → Código de integridad con clave; verifica origen, no oculta.
- **Firma digital** → Hash cifrado con la clave privada; se verifica con la pública.
- **Forward secrecy** → Claves efímeras: robar la privada después no descifra lo anterior.
- **Entropía** → Bits de aleatoriedad real de una clave; determina el espacio de búsqueda.
- **Base64** → Codificación, no cifrado; cualquiera lo decodifica.

## 4. TLS y HTTPS

- **TLS** → Protocolo que da confidencialidad, integridad y autenticación en tránsito.
- **Handshake TLS** → Negocia algoritmos, valida certificado e intercambia claves.
- **ECDHE** → Intercambio de claves con Diffie-Hellman efímero; da forward secrecy.
- **Suite TLS** → Combinación de intercambio, cifrado y hash (TLS_AES_256_GCM_SHA384).
- **Certificado X.509** → Documento firmado por una CA que liga dominio y clave pública.
- **CA** → Autoridad cuyo certificado ya está en el almacén de confianza del cliente.
- **Autofirmado** → Certificado firmado por sí mismo; el cliente no lo confía y alerta.
- **SAN** → Lista de nombres/IPs válidos en el certificado; los clientes modernos ignoran el CN.
- **HSTS** → Header que obliga a HTTPS por un tiempo; con preload viene de fábrica.
- **Downgrade** → Forzar versión o algoritmo débil; TLS 1.0 o WPA2 en transición.
- **SSL stripping** → Convertir HTTPS en HTTP en el camino; HSTS ya visto lo impide.

## 5. Ataques de red (MITM)

- **MITM** → Atacante en medio que reenvía para no cortar y poder leer.
- **ARP spoofing** → ARP falsos para que la víctima asocie el gateway a mi MAC.
- **Gratuitous ARP** → ARP no solicitado que actualiza la caché de los demás.
- **DNS spoofing** → Responder DNS falso para redirigir a un sitio propio.
- **`ip_forward`** → Habilita reenviar paquetes entre interfaces; sin esto el MITM corta.
- **Sniffing** → Capturar tráfico que pasa por la interfaz.
- **Ruta por defecto** → A dónde va todo lo que no coincide con otra ruta.
- **Detección** → ARP estático, DHCP snooping, DAI, y comparar MAC contra el gateway real.

## 6. Web y OWASP

- **OWASP Top 10** → Categorías de riesgo web más comunes (2021).
- **CWE** → Catálogo de debilidades concretas (CWE-89 SQLi, CWE-79 XSS).
- **SQL Injection** → Los datos del usuario se interpretan como código SQL.
- **Consulta parametrizada** → Código y datos viajan separados; el dato nunca se interpreta.
- **XSS reflejado** → El payload vuelve en la misma respuesta y se ejecuta.
- **XSS almacenado** → El payload queda guardado y se ejecuta al visitar la página.
- **Escape de salida** → Codificar según el contexto (HTML, atributo, JS); neutraliza.
- **Validar vs escapar** → Validar en entrada es higiene; escapar en salida es la defensa.
- **IDOR** → Cambiar un ID para acceder a recursos de otro usuario.
- **Autorización a nivel de objeto** → El servidor verifica que el recurso es del usuario.
- **CSRF** → Forzar al navegador autenticado a enviar una petición no deseada.
- **Autenticación vs autorización** → Quién eres vs qué puedes hacer.
- **Security misconfiguration** → Defaults inseguros: setup expuesto, errores verbosos, listados.
- **Secreto en el código** → Credenciales en el repo; deben ir fuera del código.

## 7. Auditoría, riesgo y método

- **PTES** → Metodología de pentest por fases (reconocimiento, explotación, post-explotación).
- **Alcance** → Qué activos se evalúan y qué está prohibido.
- **Hallazgo** → Lo que está mal, con evidencia y causa raíz.
- **Recomendación** → Qué hacer al respecto; no es lo mismo que el hallazgo.
- **CVSS** → Puntaje 0-10 con vector: AV, AC, PR, UI, S, C, I, A.
- **Severidad** → Crítica ≥9 · Alta 7-8,9 · Media 4-6,9 · Baja <4.
- **ATT&CK** → Catálogo de técnicas adversarias (T1557 ARP, T1110 cracking, T1040 sniffing).
- **Evidencia** → Captura, pcap o log que un tercero puede verificar.
- **Hash de evidencia** → SHA-256 del archivo para demostrar que no cambió.
- **Causa raíz** → La línea o configuración que produce el problema, no el síntoma.

## 8. Laboratorio y herramientas

- **Hipervisor** → Software que ejecuta VMs (VirtualBox, Proxmox).
- **Red interna (VBox)** → Switch virtual sin salida: aísla el laboratorio.
- **Bridged** → La VM se enchufa a la red física; prohibido en este proyecto.
- **Snapshot** → Punto de restauración del estado de una VM.
- **aircrack-ng** → Suite: `airmon-ng` modo monitor, `airodump-ng` captura, `aireplay-ng` inyección, `aircrack-ng` crackeo.
- **hashcat** → Crackeador; modo 22000 para WPA, `-D 1` para CPU.
- **hcxpcapngtool** → Convierte `.cap` al formato 22000 de hashcat.
- **tshark** → Wireshark en consola; `-Y` filtro de visualización, `-T fields` campos.
- **arpspoof / dnsspoof** → Envenenan ARP y responden DNS falsos (dsniff).
- **openssl** → Certificados (`req -x509`) y diagnóstico de TLS (`s_client`).
