<?php
// Registra lo recibido para poder citarlo como evidencia desde el lado del servidor.
$line = date('c')." user=".($_POST['username'] ?? '')." pass=".($_POST['password'] ?? '')."\n";
file_put_contents('/tmp/lab-creds.log', $line, FILE_APPEND);
?>
<!doctype html><html lang="es"><head><meta charset="utf-8"><title>Sesión iniciada</title></head>
<body style="font-family:sans-serif;background:#0f172a;color:#e2e8f0;padding:3rem">
<h2>Sesión iniciada</h2><p>Bienvenido al laboratorio. Esta página no contiene datos reales.</p>
</body></html>
