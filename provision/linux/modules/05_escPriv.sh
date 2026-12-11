#!/usr/bin/env bash
set -euo pipefail

echo "[*] Configurando tareas programdas :)..."

mkdir -p /opt/tareasRCR/scripts /var/log/tareas

#1. Respaldo de registro de transacciones (tarea legitima)
cat << 'EOF' > /opt/tareasRCR/scripts/respaldo.sh
#!/usr/bin/env bash
echo "$(date -u '+%Y-%m-%d %H:%M:%S') - Respaldo de registro de trasacciones" >> /var/log/tareas/respaldo.log
EOF
chown root:root /opt/tareasRCR/scripts/respaldo.sh
chmod 700 /opt/tareasRCR/scripts/respaldo.sh

#2. Tasas de cambio (vunlerable)
cat << 'EOF' > /opt/tareasRCR/scripts/tasas.sh
#!/usr/bin/env bash
echo "$(date -u '+%Y-%m-%d %H:%M:%S') - Tasas de cambio sincronizadas" >> /var/log/tareas/tasas.log
EOF
chown root:root /opt/tareasRCR/scripts/tasas.sh
chmod 777 /opt/tareasRCR/scripts/tasas.sh

#3 Telemetria ATM
cat << 'EOF' > /opt/tareasRCR/scripts/telemetria.sh
#!/usr/bin/env bash
echo "$(date -u '+%Y-%m-%d %H:%M:%S') - Telemetria ATM registrada" >> /var/log/tareas/telemetria.log
EOF
chown root:root /opt/tareasRCR/scripts/telemetria.sh
chmod 700 /opt/tareasRCR/scripts/telemetria.sh

# Cron cada minuto
cat << 'EOF' > /etc/cron.d/rcr_tareas
0 * * * * nobody /opt/tareasRCR/scripts/respaldo.sh
*/2 * * * * root /opt/tareasRCR/scripts/tasas.sh
0 * * * * nobody /opt/tareasRCR/scripts/telemetria.sh
EOF
chmod 644 /etc/cron.d/rcr_tareas

chmod 711 /opt/tareasRCR/scripts /opt/tareasRCR
chmod 700 /var/log/tareas

systemctl enable --now cron >/dev/null 2>&1 || systemctl restart cron >/dev/null 2>&1 || true

cat << 'EOF' > /home/vagrant/Advertencia.txt
Aviso importante: Anterior tecnico dejo configurado por defecto AlwaysIntaller Win, quitar inmediatamente
EOF
chown root:root /home/vagrant/Advertencia.txt
chmod 600 /home/vagrant/Advertencia.txt

echo "[+] Listo"
