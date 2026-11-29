# Ejercicio 3 — Seguridad en el desarrollo web (25 puntos)

| # | Script | Máquina | Qué hace |
|---|---|---|---|
| 01 | `gw/01-poc.sh` | gw | los 5 PoC contra el estado vulnerable |
| 02 | `gw/02-verify.sh` | gw | los mismos 5 contra la versión parcheada |
| 03 | `host/01-generar-informe.sh` | host | genera DOCX y PDF del informe |

## Cómo se demuestra el antes/después

```bash
# 1. volver al baseline vulnerable y desplegarlo en el gateway
git checkout e531814 -- 03-web/app
# 2. correr los PoC  -> 4 hashes, script ejecutable, uid=33, 5 usuarios
bash scripts_ejercicios/ejercicio3/gw/01-poc.sh
# 3. volver al estado parcheado
git checkout HEAD -- 03-web/app
# 4. verificar -> 0 hashes, 0 scripts, IP rechazada, Access denied
bash scripts_ejercicios/ejercicio3/gw/02-verify.sh
```

## Los cinco hallazgos y su corrección

| Vuln | CWE | Corrección | Commit |
|---|---|---|---|
| SQLi | CWE-89 | consulta preparada (`mysqli_prepare` + `bind_param`) | `989894f` |
| XSS reflejado | CWE-79 | `htmlspecialchars(ENT_QUOTES)` en salida | `8db4f67` |
| XSS almacenado | CWE-79 | escape en `dvwaGuestbook()` | `f376542` |
| Command injection | CWE-78 | `filter_var` + `escapeshellarg` | `61c75cc` |
| IDOR | CWE-639 | comprobación de rol admin | `0d587ce` |

## Qué debes poder explicar

- Por qué filtrar comillas no arregla la SQLi y separar código/datos sí.
- Por qué para XSS se escapa en **salida** y no se borra en entrada.
- Por qué el IDOR se corrige en el servidor y no ocultando el endpoint.
