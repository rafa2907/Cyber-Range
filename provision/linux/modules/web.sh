#!/usr/bin/env bash
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive

PORT="${1:-8080}"
WEB_ROOT="/var/www/cyberrange"
CONF_FILE="/etc/apache2/sites-available/cyberrange.conf"

echo "[ ]Instalando apache"
apt-get update -qq
apt-get install -y -qq apache2 php libapache2-mod-php

if ! grep -qE "^Listen[[:space:]]+${PORT}\b" /etc/apache2/ports.conf; then
    echo "Listen ${PORT}" >> /etc/apache2/ports.conf
fi

cat <<EOF > "${CONF_FILE}"
<VirtualHost *:${PORT}>
    ServerName RCRportal.local
    DocumentRoot ${WEB_ROOT}

    <Directory ${WEB_ROOT}>
        Options -Indexes +FollowSymLinks
        AllowOverride All
        Require all granted
    </Directory>

    ErrorLog \${APACHE_LOG_DIR}/cyberrangeError.log
    CustomLog \${APACHE_LOG_DIR}/cyberrangeAccess.log combined
</VirtualHost>
EOF

mkdir -p "${WEB_ROOT}"
cat <<'EOF' > "${WEB_ROOT}/index.php"
<?php
header('Content-Type: text/plain; charset=utf-8');
echo "Sistema Real Casa de Reserva: En linea\n";
EOF

a2dissite -q 000-default.conf || true
a2ensite -q cyberrange.conf
apache2ctl configtest
systemctl enable --now apache2
systemctl reload apache2
echo "[+] Servicio web apaceh creado exitosamente"

a2enmod -q rewrite

mkdir -p "${WEB_ROOT}/boveda"

cat <<'EOF' > "${WEB_ROOT}/boveda/.htaccess"
RewriteEngine On
RewriteCond %{HTTP:X-Internal-Gateway} !^10\.0\.0\.1$
RewriteRule ^ - [F,L]
EOF

cat <<'EOF' > "${WEB_ROOT}/boveda/respaldoTransacciones.php"
<?php
header('Content-Type: text/plain; charset=utf-8');
echo "=== Real Casa de Reserva: Respaldo de Transacciones ===\n";
echo "=== El Accesso queda restringido para personal no autorizado===\n";
echo "tx_id,timestamp,origen,destino,monto,estado,observaciones\n";
echo "TX-90411,2026-12-09T02:00:01Z,CTA-0019283,CTA-0048192,14500.00,COMPLETADA,Liquidacion nocturna SPEI\n";
echo "TX-90412,2026-12-09T02:00:04Z,CTA-0083712,CTA-0011204,3200.50,COMPLETADA,Transferencia interbancaria\n";
echo "TX-90413,2026-12-09T02:01:15Z,ATM-NODO-04,BOVEDA-CENTRAL,85000.00,PENDIENTE,Error cron /opt/bank/atm_sync.sh - auth atm_ops:R3serva_Batch26!\n";
EOF

cat <<'EOF' > "${WEB_ROOT}/robots.txt"
User-agent: *
Disallow: /boveda/
EOF

cat <<'EOF' > "${WEB_ROOT}/index.php"
<?php
header('X-Internal-Gateway: 10.0.0.1');
header('Content-Type: text/plain; charset=utf-8');
echo "Sistema Real Casa de Reserva: En linea\n";
EOF

chown -R www-data:www-data "${WEB_ROOT}"
systemctl restart apache2
