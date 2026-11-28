<?php
$output = "";
$error = "";

// El formulario envía el parámetro por POST o GET (soporta ambos para pruebas con Burp/curl)
$target = $_REQUEST['nodo'] ?? '';

if ($target !== '') {
    // FILTRO "REALISTA" CON FALLA DE IMPLEMENTACIÓN (CWE-78):
    // 1. El desarrollador bloqueó separadores clásicos (; & | ` > < $) y espacios en blanco.
    // 2. Validó con regex que inicie como IPv4, pero olvidó anclar el final con \z (y %0a salta línea).
    //    Vector de evasión: 127.0.0.1%0acat%09/var/www/config/enlace_atm.ini (usando tabulador %09 en vez de espacio).
    if (preg_match('/[;&|`><$ ]/', $target)) {
        $error = "Política de entrada: caracteres de control o espacios no permitidos.";
    } elseif (!preg_match('/^[0-9]{1,3}(\.[0-9]{1,3}){3}/', $target)) {
        $error = "Formato inválido: especifique una dirección IPv4 de terminal.";
    } else {
        $output = shell_exec("ping -c 1 -W 1 " . $target . " 2>&1");
    }
}
?>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>RCR — Verificación de Nodos Transaccionales</title>
  <style>
    * { box-sizing: border-box; margin: 0; padding: 0; }
    body {
      background: #fafafa;
      color: #0a0a0a;
      font-family: "Helvetica Neue", Helvetica, Inter, Arial, sans-serif;
      -webkit-font-smoothing: antialiased;
    }
    .topbar {
      display: grid;
      grid-template-columns: 120px 1fr 180px;
      border-bottom: 1px solid #0a0a0a;
      height: 52px;
      background: #ffffff;
      font-size: 11px;
      letter-spacing: 0.16em;
      text-transform: uppercase;
    }
    .topbar > div { display: flex; align-items: center; padding: 0 22px; }
    .topbar .brand { font-weight: 700; border-right: 1px solid #0a0a0a; justify-content: center; }
    .topbar .status { border-left: 1px solid #0a0a0a; justify-content: center; color: #525252; }

    .wrap {
      max-width: 880px;
      margin: 72px auto;
      padding: 0 28px;
    }
    .kicker {
      font-size: 11px;
      letter-spacing: 0.2em;
      text-transform: uppercase;
      color: #737373;
      margin-bottom: 16px;
    }
    h1 {
      font-size: 38px;
      font-weight: 700;
      letter-spacing: -0.03em;
      margin-bottom: 14px;
    }
    .lead {
      font-size: 14px;
      color: #525252;
      line-height: 1.6;
      max-width: 560px;
      margin-bottom: 40px;
    }
    form {
      display: flex;
      border: 1px solid #0a0a0a;
      background: #ffffff;
    }
    input[type=text] {
      flex: 1;
      border: none;
      padding: 16px 18px;
      font-size: 14px;
      font-family: ui-monospace, SFMono-Regular, Menlo, Consolas, monospace;
      color: #0a0a0a;
      background: transparent;
      outline: none;
    }
    button {
      border: none;
      border-left: 1px solid #0a0a0a;
      background: #0a0a0a;
      color: #ffffff;
      padding: 0 28px;
      font-size: 11px;
      letter-spacing: 0.18em;
      text-transform: uppercase;
      cursor: pointer;
    }
    button:hover { background: #262626; }

    .msg-err {
      margin-top: 24px;
      padding: 14px 18px;
      border-left: 2px solid #0a0a0a;
      background: #f0f0f0;
      font-size: 13px;
      color: #171717;
    }
    .terminal {
      margin-top: 32px;
      border: 1px solid #d4d4d4;
      background: #ffffff;
    }
    .terminal-head {
      padding: 10px 16px;
      border-bottom: 1px solid #e5e5e5;
      font-size: 10px;
      letter-spacing: 0.18em;
      text-transform: uppercase;
      color: #737373;
    }
    pre {
      padding: 20px 18px;
      font-size: 12.5px;
      line-height: 1.6;
      font-family: ui-monospace, SFMono-Regular, Menlo, Consolas, monospace;
      color: #171717;
      overflow-x: auto;
    }
  </style>
</head>
<body>
  <header class="topbar">
    <div class="brand">RCR</div>
    <div>Subsistema de Telemetría de Enlaces</div>
    <div class="status">Nodo 56.10</div>
  </header>

  <main class="wrap">
    <div class="kicker">Operación Interna &middot; Red Mayorista</div>
    <h1>Diagnóstico ICMP de Terminales</h1>
    <p class="lead">
      Comprobación de latencia hacia dispensadores remotos y cámaras secundarias. Las consultas quedan sujetas a validación de formato IPv4.
    </p>

    <form method="GET" action="/">
      <input type="text" name="nodo" placeholder="192.168.56.10" value="<?= htmlspecialchars($target) ?>" autocomplete="off">
      <button type="submit">Consultar</button>
    </form>

    <?php if ($error !== ""): ?>
      <div class="msg-err"><?= htmlspecialchars($error) ?></div>
    <?php endif; ?>

    <?php if ($output !== ""): ?>
      <div class="terminal">
        <div class="terminal-head">Salida del colector</div>
        <pre><?= htmlspecialchars($output) ?></pre>
      </div>
    <?php endif; ?>
  </main>
</body>
</html>
