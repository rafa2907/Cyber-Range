#!/usr/bin/env bash
set -euo pipefail

echo "[*] Configurando dominio interno ficticio (rcr.intra - Real Casa de Reserva) y logs base..."

# Dominio interno falso para entorno realista (Sección 15)
if ! grep -q "rcr.intra" /etc/hosts; then
  cat << 'EOF' >> /etc/hosts
192.168.56.10 intranet.rcr.intra atm-mon.rcr.intra ftp.rcr.intra
192.168.56.20 boveda-win.rcr.intra
EOF
fi

# Directorio centralizado de evidencias/logs del cyber range
mkdir -p /var/log/cyberrange
chmod 755 /var/log/cyberrange

# Asegurar rsyslog activo para trazabilidad (auth.log, syslog)
systemctl enable rsyslog >/dev/null 2>&1 || true
systemctl restart rsyslog >/dev/null 2>&1 || true

# Habilitar autenticación por contraseña en SSH (necesario para pruebas de acceso)
if [ -f /etc/ssh/sshd_config ]; then
  sed -i 's/^#*PasswordAuthentication.*/PasswordAuthentication yes/' /etc/ssh/sshd_config
  systemctl restart ssh || systemctl restart sshd || true
fi
