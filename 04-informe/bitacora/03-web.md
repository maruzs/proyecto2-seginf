# Bitácora — Ejercicio 3: SSDLC sobre DVWA

**Escenario:** copia local de DVWA con git, nivel de seguridad `low`, parches aplicados al fuente
(no cambiar el nivel). Un commit por corrección, más un baseline vulnerable etiquetado.

## Regla de oro

Cambiar el `security level` a `high` **no es una remediación**. El parche se hace en el código y el
nivel se queda en `low` para que el antes/después sea comparable y demostrable en vivo.

## Tabla de vulnerabilidades

Llena una fila por vulnerabilidad. Los IDs se usan en el informe.

| ID | Vulnerabilidad | OWASP | CWE | CVSS (vector) | PoC | Commit del fix | ¿Verificado? |
|---|---|---|---|---|---|---|---|
| V-01 | SQL Injection | A03 | CWE-89 | | | | |
| V-02 | XSS reflejado | A03 | CWE-79 | | | | |
| V-03 | XSS almacenado | A03 | CWE-79 | | | | |
| V-04 | Command Injection | A03 | CWE-78 | | | | |
| V-05 | IDOR / Broken Access Control | A01 | CWE-639 | | | | |
| V-06 | Criptografía débil (MD5) | A02 | CWE-916 | | | | |
| V-07 | Fuerza bruta / sesión | A07 | CWE-307 | | | | |
| V-08 | Security Misconfiguration | A05 | CWE-16 | | | | |

Necesitas **mínimo 5**; V-06 y V-07 son buenos comodines si el profesor pide «agrega otra en vivo».

## Checklist de cierre

### Explotación
- [ ] Cada vuln tiene PoC reproducible en 3 pasos o menos.
- [ ] Cada PoC tiene captura y el payload exacto usado.
- [ ] Cada vuln está clasificada con OWASP Top 10 y CWE.
- [ ] Sé explicar la causa raíz en el código (la línea concreta), no solo el síntoma.

### Remediación
- [ ] Cada fix es un commit independiente, con mensaje que nombra la vuln.
- [ ] Sé explicar por qué el fix cierra la causa raíz y no solo el payload que probé.
- [ ] Verifiqué que la funcionalidad sigue operando (no rompí la app).
- [ ] El baseline vulnerable está etiquetado (`vulnerable-baseline`) y sin modificar.

### Verificación
- [ ] Repetí el ataque original contra la versión corregida y ya no funciona.
- [ ] Probé una variante del payload (no solo el mismo string) para demostrar que el fix es real.
- [ ] Tengo el `git log --oneline` con la secuencia baseline → fixes.

## Preguntas de defensa de este bloque

1. ¿Por qué una consulta parametrizada cierra la SQLi aunque el atacante cambie el payload?
2. Diferencia entre validar en entrada y escapar en salida. ¿Cuál usaste para XSS y por qué?
3. ¿Por qué `htmlspecialchars` con `ENT_QUOTES` y no solo `strip_tags`?
4. ¿Qué es IDOR y por qué el fix debe ser una comprobación de propiedad, no ocultar el ID?
5. ¿Por qué Argon2id y no MD5 con salt? ¿Qué parámetros importan?
6. ¿Cómo migras contraseñas ya almacenadas con MD5 sin pedirle la clave a todos los usuarios?
7. ¿Qué es CSRF y por qué el token no se arregla con HTTPS?
8. En tu tabla, ¿por qué esa vulnerabilidad tiene ese CVSS y no uno más alto?

## Notas libres

______________________________________________________________________________
