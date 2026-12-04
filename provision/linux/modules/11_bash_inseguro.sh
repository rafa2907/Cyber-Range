#!/usr/bin/env bash
set -euo pipefail

mkdir -p /opt/operaciones/bitacora_ti

cat << 'EOF' > /opt/operaciones/bitacora_ti/entrega_turno_nov.txt
Entrega de guardia - Infraestructura (Carlos M.)
------------------------------------------------
- Ojo: el usuario svc_respaldos sigue activo porque el cron de la madrugada lo ocupa.
- Si falla la sincronización, revisar el host interno 192.168.56.20 (SRV-BK02).
- Quedó pendiente quitar los permisos abiertos del script de mantenimiento en /usr/local/bin/limpieza_logs.sh antes de auditoría.
- Cualquier bronca escribir a guardias-ti@veracorp.local o con Lorena (lorena.sistemas@veracorp.local).
EOF

cat << 'EOF' > /opt/operaciones/bitacora_ti/correos_admin.csv
nombre,rol,correo,nota
Roberto Aguilar,SysAdmin Senior,roberto.aguilar@veracorp.local,Administra nodos Linux y respaldos
Lorena Méndez,Soporte N2,lorena.mendez@veracorp.local,Tiene acceso temporal a scripts de despliegue
Carlos Morales,Becario Infra,carlos.morales@veracorp.local,Pendiente revocar acceso SSH de pruebas
EOF

chmod 755 /opt/operaciones /opt/operaciones/bitacora_ti
chmod 644 /opt/operaciones/bitacora_ti/*

