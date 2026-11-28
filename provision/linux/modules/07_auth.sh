#!/usr/bin/env bash
set -euo pipefail

echo "[*] Configurando modulo de cuentas de laboratorio (Elemento 7)..."

# Limpiar archivos de prueba previos si existieran
rm -f /opt/backup/notas_admin.txt /opt/backup/registro_boveda.txt

# Cuenta corporativa de infraestructura (mencionada en el directorio interno)
if ! id "m.velazquez" &>/dev/null; then
  useradd -m -s /bin/bash m.velazquez
fi
echo "m.velazquez:Reserva2026" | chpasswd

# Cuenta de servicio con credencial reutilizada desde configuracion de aplicacion (CWE-256 / CWE-521)
if ! id "svc_enlace" &>/dev/null; then
  useradd -m -s /bin/bash svc_enlace
fi
echo "svc_enlace:Enlace#RCR_904" | chpasswd

mkdir -p /home/svc_enlace/auditoria
cat << 'EOF' > /home/svc_enlace/auditoria/bitacora_conciliacion.log
[2026-11-28 08:00:02] INFO  Sincronizacion completada hacia nodo secundario 192.168.56.20
[2026-11-28 08:15:00] INFO  Verificacion de lote mayorista #4092 - Estado: CERRADO
[2026-11-28 08:15:01] AUDIT Registro de verificacion: RCR-AUDIT-07-4410
EOF
chown -R svc_enlace:svc_enlace /home/svc_enlace/auditoria
chmod 750 /home/svc_enlace/auditoria
