# Manifiesto de evidencia

> Cada archivo de evidencia se registra aquí al crearlo, con su hash. Es lo que convierte una
> carpeta de capturas en una cadena de evidencia verificable y lo que citas en el informe.

Generar los hashes:

```bash
find . -type f \( -name '*.pcap' -o -name '*.png' -o -name '*.txt' -o -name '*.json' \) \
  -exec sha256sum {} + | sort -k2 >> evidencias/MANIFEST.md
```

## Registro

| Fecha | Archivo | Ejercicio | Qué demuestra | SHA-256 (primeros 16) |
|---|---|---|---|---|
| | | | | |

## Reglas

1. Se registra **inmediatamente** después de capturar, no al final del proyecto.
2. El nombre del archivo describe el resultado (`wpa2-handshake.pcap`), no la herramienta (`airodump2.cap`).
3. Los `.pcap` grandes se guardan comprimidos y se registra el hash del comprimido.
4. La captura de pantalla debe incluir el contexto: terminal con el comando, o Wireshark con el filtro visible.
5. Nada de evidencia inventada o recreada de memoria: si se perdió, se repite el paso.
