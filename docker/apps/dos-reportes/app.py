#!/usr/bin/env python3
# Elemento 12 - Aplicacion vulnerable a DoS
# Real Casa de Reserva (rcr.intra) - "Generador de reportes de reserva"
#
# OBJETIVO DIDACTICO: demostrar una Denegacion de Servicio causada por:
#   (1) servidor de UN SOLO HILO (atiende una peticion a la vez)
#   (2) SIN LIMITE al trabajo que pide el usuario (no valida la entrada)
#   (3) SIN timeout
# NO es malware, no se propaga, solo afecta a este servicio de laboratorio.

import time
from http.server import BaseHTTPRequestHandler, HTTPServer
from urllib.parse import urlparse, parse_qs

HOST = "0.0.0.0"
PORT = 8086

def generar_reporte(folios: int) -> int:
    # Trabajo costoso PROPORCIONAL a lo que pide el usuario, SIN LIMITE.
    # Aqui vive la vulnerabilidad: el cliente decide cuanto trabaja el servidor.
    total = 0
    for i in range(folios * 100000):
        total += i
    return total

class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        ruta = urlparse(self.path)
        params = parse_qs(ruta.query)

        if ruta.path == "/":
            self._responder(200, "Portal de Reportes RCR. Prueba: /reporte?folios=5")
            return

        if ruta.path == "/reporte":
            # VULNERABLE: no se valida 'folios'. El usuario decide la carga.
            folios = int(params.get("folios", ["5"])[0])
            inicio = time.time()
            resultado = generar_reporte(folios)
            dur = time.time() - inicio
            self._responder(200,
                f"Reporte de {folios} folios generado en {dur:.2f}s (control={resultado})")
            return

        self._responder(404, "Recurso no encontrado")

    def _responder(self, codigo, texto):
        self.send_response(codigo)
        self.send_header("Content-Type", "text/plain; charset=utf-8")
        self.end_headers()
        self.wfile.write((texto + "\n").encode("utf-8"))

    def log_message(self, formato, *args):
        print("[rcr-dos]", self.address_string(), formato % args)

if __name__ == "__main__":
    # HTTPServer es de UN SOLO HILO a proposito: atiende una peticion a la vez.
    servidor = HTTPServer((HOST, PORT), Handler)
    print(f"[rcr-dos] Generador de reportes escuchando en {HOST}:{PORT} (un solo hilo)")
    servidor.serve_forever()
