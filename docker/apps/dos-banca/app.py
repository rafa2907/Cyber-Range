#!/usr/bin/env python3
# Elemento 12 (version vistosa) - DoS en "Banca en linea RCR"
# Misma vulnerabilidad: un solo hilo + parametro 'meses' sin limite + sin timeout.
# No es malware. Solo afecta a este servicio de laboratorio.

import time
from http.server import BaseHTTPRequestHandler, HTTPServer
from urllib.parse import urlparse, parse_qs

HOST = "0.0.0.0"
PORT = 8088

PORTAL = """<!DOCTYPE html>
<html lang="es"><head><meta charset="utf-8">
<title>Real Casa de Reserva - Banca en linea</title>
<style>
 body{font-family:Arial,Helvetica,sans-serif;background:#f4f1fb;margin:0;color:#2c2c3a}
 header{background:#34C746;color:#fff;padding:18px 24px;font-size:20px;font-weight:bold}
 .card{max-width:620px;margin:40px auto;background:#fff;border-radius:12px;
       box-shadow:0 6px 20px rgba(106,27,154,.15);padding:28px}
 h2{color:#6A1B9A;margin-top:0}
 input,button{font-size:16px;padding:10px;border-radius:8px;border:1px solid #d6c7e6}
 button{background:#44C1CF;color:#fff;border:none;cursor:pointer;font-weight:bold}
 .nota{color:#8a8a9a;font-size:13px;margin-top:16px}
</style></head>
<body>
<header>Real Casa de Reserva — Banca en linea</header>
<div class="card">
  <h2>Generar estado de cuenta</h2>
  <p>Consulta el movimiento historico de tu boveda.</p>
  <form action="/estado_cuenta" method="get">
    <label>Meses a consultar: </label>
    <input type="number" name="meses" value="3" min="1">
    <button type="submit">Generar</button>
  </form>
  <p class="nota">Entorno academico ficticio (rcr.intra). Servicio de laboratorio.</p>
</div>
</body></html>
"""

def compilar_movimientos(meses: int) -> int:
    # Trabajo costoso PROPORCIONAL a 'meses', SIN LIMITE (la vulnerabilidad).
    total = 0
    for i in range(meses * 100000):
        total += i
    return total

class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        ruta = urlparse(self.path)
        params = parse_qs(ruta.query)
        if ruta.path == "/":
            self._html(200, PORTAL)
            return
        if ruta.path == "/estado_cuenta":
            # VULNERABLE: 'meses' no se valida. El cliente decide la carga.
            meses = int(params.get("meses", ["3"])[0])
            inicio = time.time()
            control = compilar_movimientos(meses)
            dur = time.time() - inicio
            cuerpo = f"""<!DOCTYPE html><html><head><meta charset="utf-8">
<title>Estado de cuenta</title>
<style>body{{font-family:Arial;background:#f4f1fb;color:#2c2c3a;padding:40px}}
.card{{max-width:620px;margin:auto;background:#fff;border-radius:12px;padding:28px;
box-shadow:0 6px 20px rgba(106,27,154,.15)}} h2{{color:#6A1B9A}}</style></head>
<body><div class="card"><h2>Estado de cuenta - Boveda RCR</h2>
<p>Se compilaron <b>{meses}</b> meses de movimientos en <b>{dur:.2f}s</b>.</p>
<p>Saldo ficticio: $ {control % 1000000:,}</p>
<p><a href="/">Volver al portal</a></p></div></body></html>"""
            self._html(200, cuerpo)
            return
        self._html(404, "<h1>404 - Recurso no encontrado</h1>")

    def _html(self, codigo, html):
        self.send_response(codigo)
        self.send_header("Content-Type", "text/html; charset=utf-8")
        self.end_headers()
        self.wfile.write(html.encode("utf-8"))

    def log_message(self, formato, *args):
        print("[rcr-dos-banca]", self.address_string(), formato % args)

if __name__ == "__main__":
    servidor = HTTPServer((HOST, PORT), Handler)
    print(f"[rcr-dos-banca] Banca en linea RCR escuchando en {HOST}:{PORT} (un solo hilo)")
    servidor.serve_forever()
