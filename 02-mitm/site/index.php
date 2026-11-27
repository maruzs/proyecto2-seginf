<?php
// Página de login de la "intranet" del laboratorio.
// Sirve para que la víctima introduzca credenciales y podamos demostrar
// qué se ve cuando el tráfico viaja en HTTP y qué no cuando va por TLS.
?>
<!doctype html>
<html lang="es">
<head><meta charset="utf-8"><title>Intranet Laboratorio</title>
<style>body{font-family:sans-serif;background:#0f172a;color:#e2e8f0;display:flex;
justify-content:center;align-items:center;height:100vh;margin:0}
form{background:#1e293b;padding:2rem;border-radius:8px;width:320px}
input{width:100%;padding:.5rem;margin:.4rem 0;border-radius:4px;border:1px solid #334155}
button{width:100%;padding:.6rem;background:#2563eb;color:#fff;border:0;border-radius:4px}</style>
</head>
<body>
<form method="POST" action="login.php">
  <h2>Intranet</h2>
  <input name="username" placeholder="Usuario" autocomplete="off" required>
  <input name="password" type="password" placeholder="Contraseña" autocomplete="off" required>
  <button type="submit">Ingresar</button>
</form>
</body></html>
