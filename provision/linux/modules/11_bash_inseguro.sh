#!/usr/bin/env bash
set -euo pipefail

mkdir -p /var/log/app_interna

cat << 'SCRIPT' > /usr/local/bin/limpieza_logs.sh
#!/usr/bin/env bash
echo "[Elemento 11a] Ejecutando limpieza de logs en /var/log/app_interna (rcr.intra)..."
find /var/log/app_interna -type f -name "*.log" -mtime +7 -delete 2>/dev/null || true
echo "[Elemento 11a] Limpieza completada."
SCRIPT

chown root:root /usr/local/bin/limpieza_logs.sh
chmod 777 /usr/local/bin/limpieza_logs.sh
chmod 755 /var/log/app_interna
