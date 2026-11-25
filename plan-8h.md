# Plan de la sesión larga (14:00–22:00)

## Expectativa honesta

Ocho horas alcanzan para: **Ej.1 funcionando, Ej.2 funcionando, Ej.3 con 5 vulns y sus parches,
y el esqueleto del informe con la evidencia ya ordenada.** No alcanzan para la versión pulida del
informe, el video ni dos defensas simuladas. Eso queda para el fin de semana.

La regla que hace que esto funcione: **no se avanza de bloque sin cerrar la bitácora.** Si no
puedes escribir qué hiciste y por qué, el bloque no está terminado, aunque el comando haya salido bien.

## Cronograma

| Hora | Bloque | Objetivo | Se considera terminado cuando… |
|---|---|---|---|
| 13:45 | Pre-flight | Repo, snapshot, red | `VBoxManage list vms` OK, snapshot `pre-lab` tomado, `RED.md` completado con tus nombres reales |
| 14:00–14:30 | B0 | Andamiaje | Repo commiteado, `scope.md` y `RED.md` llenos, DVWA descargado en la VM |
| 14:30–17:00 | B1 | Ej.1 completo | Handshake WPA2 crackeado, SAE capturado y explicado, WEP roto o justificado, 3 contramedidas con re-ataque |
| 17:00–18:30 | B2 | Ej.2 | Credenciales HTTP visibles en el .pcap, servicio TLS que resiste, notas de criptografía escritas |
| 18:30–19:00 | Pausa | — | Comer, estirar, no tocar el teclado |
| 19:00–21:00 | B3 | Ej.3 | 5 vulns con PoC y 5 commits de corrección, verificación repetida |
| 21:00–21:45 | B4 | Informe base | `informe.md` con las 6 secciones, tabla de hallazgos con CVSS y ATT&CK |
| 21:45–22:00 | Cierre | Commit, push, snapshots | Repo remoto actualizado, lista de pendientes escrita |

## Líneas de corte (si te atascas)

Están pensadas para que un bloque no se coma la tarde. Si llegas al corte, **pasamos al siguiente**
y el pendiente queda anotado para el fin de semana.

| Si a las… | …y esto no funciona | Decisión |
|---|---|---|
| 15:15 | hwsim no levanta el AP | Revisamos juntos 15 min; si no, se usa el router real como AP y hwsim solo para WEP |
| 16:15 | WEP no captura IVs | Se documenta el fallo y se sigue con WPA2/WPA3. WEP queda para el finde |
| 16:45 | Hashcat no rompe la clave | Bajar tamaño de lista / usar máscara más corta. No pelearse con el GPU |
| 18:15 | TLS no levanta | Usar certificado autofirmado y seguir; el punto es demostrar la resistencia, no la CA |
| 20:30 | Vas por la vuln 3 | Cerrar con 3 hoy, las 2 restantes el sábado. Igual necesitas 5 para la entrega |

## Reglas de la sesión

1. **15 minutos de atasco máximo.** Pasado eso, me pegas el comando y la salida completa; no seguimos adivinando.
2. **Snapshot antes de cada bloque** (`VBoxManage snapshot <vm> take <nombre>`). Si un ataque deja la VM rara, restauras y sigues.
3. **Commit al cerrar cada bloque**, con mensaje en inglés y alcance claro (`feat(wifi): capture WPA2 handshake`).
4. **Bitácora antes de avanzar**, no al final de la noche. Lo que se deja para después no se escribe.
5. **Nada de la LAN real.** Todo el tráfico de ataque ocurre en `intnet-lab`. Si un comando menciona tu red doméstica, se detiene.
6. **Nada de copiar y pegar sin entender.** Si no sabes qué hace un flag, preguntas antes de ejecutarlo; es exactamente lo que te van a preguntar en la defensa.

## Qué queda para el fin de semana

- Informe final ≤6 páginas, con redacción propia y CVSS calculado.
- Las 2 vulns que falten si nos atrasamos.
- Captura real de RF con el TL-WN821N (opcional, si inyecta).
- Video con cámara, un día antes de la defensa.
- Dos defensas simuladas: la segunda es la que decide si estás listo.
