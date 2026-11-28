#!/usr/bin/env bash
set -euo pipefail

echo "[*] Configurando modulo de servicio de red interno (Elemento 15 - Rsync)..."

export DEBIAN_FRONTEND=noninteractive
apt-get install -y rsync

# Desactivar vsftpd previo si estuviera activo en la VM
if systemctl list-unit-files | grep -q "^vsftpd.service"; then
  systemctl stop vsftpd || true
  systemctl disable vsftpd || true
fi

# Crear directorio expuesto por rsync (respaldo interno mal segmentado - CWE-284 / CWE-319)
mkdir -p /srv/rsync/conciliacion_bak
cat << 'EOF' > /srv/rsync/conciliacion_bak/arquitectura_nodos.txt
NOTAS DE INFRAESTRUCTURA INTERNA - RCR (rcr.intra)
--------------------------------------------------
1. Portal institucional: puerto 80/tcp
2. Subsistema de telemetria ICMP: puerto 8081/tcp (ruta de configuracion local: /var/www/config/enlace_atm.ini)
3. Nodo secundario Windows: 192.168.56.20
4. Codigo de verificacion documental: RCR-AUDIT-15-7820
EOF
chmod -R 755 /srv/rsync/conciliacion_bak

cat << 'EOF' > /etc/rsyncd.conf
uid = nobody
gid = nogroup
use chroot = yes
max connections = 10
log file = /var/log/cyberrange/rsyncd.log
pid file = /var/run/rsyncd.pid

[conciliacion_bak]
    path = /srv/rsync/conciliacion_bak
    comment = Respaldos de configuracion operativa RCR
    read only = yes
    list = yes
EOF

systemctl enable rsync >/dev/null 2>&1 || true
systemctl restart rsync
