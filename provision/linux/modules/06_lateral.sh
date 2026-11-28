#!/usr/bin/env bash
set -euo pipefail

echo "[*] Configurando modulo #6 (1/2): Movimiento lateral interno por llave SSH mal protegida..."

# Asegurar que existan las cuentas involucradas
id "svc_enlace" &>/dev/null || useradd -m -s /bin/bash svc_enlace
id "m.velazquez" &>/dev/null || useradd -m -s /bin/bash m.velazquez

mkdir -p /opt/respaldos_red /home/m.velazquez/.ssh /home/m.velazquez/documentos

# Generar par de llaves interno para pivote entre cuentas/nodos si no existe
if [ ! -f /opt/respaldos_red/id_ed25519_infra ]; then
  ssh-keygen -t ed25519 -f /opt/respaldos_red/id_ed25519_infra -N "" -C "m.velazquez@rcr.intra" >/dev/null
fi

# Permisos demasiado permisivos en carpeta compartida interna (CWE-732)
chmod 755 /opt/respaldos_red
chmod 644 /opt/respaldos_red/id_ed25519_infra

# Autorizar llave en la cuenta de m.velazquez
cat /opt/respaldos_red/id_ed25519_infra.pub > /home/m.velazquez/.ssh/authorized_keys
chmod 700 /home/m.velazquez/.ssh
chmod 600 /home/m.velazquez/.ssh/authorized_keys
chown -R m.velazquez:m.velazquez /home/m.velazquez/.ssh

cat << 'EOF' > /home/m.velazquez/documentos/enlace_secundario.txt
COORDINACION DE INFRAESTRUCTURA RCR
-----------------------------------
Nodo secundario contable (Windows): 192.168.56.20
Recurso compartido previsto: \\192.168.56.20\Conciliacion
Codigo de verificacion lateral (Linux): RCR-AUDIT-06A-5521
EOF
chown -R m.velazquez:m.velazquez /home/m.velazquez/documentos
chmod 700 /home/m.velazquez/documentos
