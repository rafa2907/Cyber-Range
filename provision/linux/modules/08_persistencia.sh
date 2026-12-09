#!/usr/bin/env bash
set -euo pipefail

echo "[*] Configurando modulo #8: Servicio persistente documentado y detectable..."

mkdir -p /opt/rcr_persistencia

cat << 'EOF' > /opt/rcr_persistencia/servicio_estado.py
#!/usr/bin/env python3
import socket

HOST = "0.0.0.0"
PORT = 4444

with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as s:
    s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
    s.bind((HOST, PORT))
    s.listen(5)
    while True:
        conn, addr = s.accept()
        with conn:
            conn.sendall(
                b"RCR-PERSISTENCE-SERVICE (Solo laboratorio controlado)\n"
                b"Codigo de verificacion: RCR-AUDIT-08-2190\n"
            )
EOF
chmod 755 /opt/rcr_persistencia/servicio_estado.py

cat << 'EOF' > /etc/systemd/system/rcr-audit-sync.service
[Unit]
Description=Servicio persistente de auditoria RCR (Elemento 8 - Activable y detectable)
After=network.target

[Service]
Type=simple
ExecStart=/usr/bin/python3 /opt/rcr_persistencia/servicio_estado.py
Restart=always
User=nobody

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl enable rcr-audit-sync.service >/dev/null 2>&1 || true
systemctl restart rcr-audit-sync.service
