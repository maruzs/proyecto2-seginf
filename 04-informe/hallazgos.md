# Tabla maestra de hallazgos

> Fuente única para el informe y para la defensa. Se actualiza al cerrar cada bloque.
> El ID se cita en el informe, en el mapeo ATT&CK y en los commits.

| ID | Título | Ejercicio | Severidad | CVSS | OWASP | CWE | ATT&CK | Estado | Commit / evidencia |
|---|---|---|---|---|---|---|---|---|---|
| H-01 | | 1 | | | | | T1110 | | |
| H-02 | | 1 | | | | | T1557 | | |
| H-03 | | 1 | | | | | T1040 | | |
| H-04 | | 2 | | | | | T1557 | | |
| H-05 | | 2 | | | | | T1040 | | |
| H-06 | | 3 | | | | | T1190 | | |
| H-07 | | 3 | | | | | | | |
| H-08 | | 3 | | | | | | | |

## Criterios de severidad que debes poder defender

| Severidad | Cuándo la usas en este proyecto |
|---|---|
| Crítica | Compromiso directo de credenciales o ejecución remota sin interacción |
| Alta | Interceptación de sesión, inyección explotable, acceso a datos de otros usuarios |
| Media | Requiere condiciones locales o interacción del usuario; impacto acotado |
| Baja | Divulgación menor, configuración deficiente sin explotación directa |

## Regla

Si dos hallazgos comparten la misma causa raíz, se presentan juntos y se corrigen en un solo commit.
Un informe con 12 hallazgos que son el mismo problema tres veces se lee como inexperto.
