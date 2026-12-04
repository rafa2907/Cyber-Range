#!/usr/bin/env bash
set -euo pipefail

mkdir -p /opt/corp_osint

printf '%s\n' \
  "Directorio interno de pruebas (entorno Cyber Range):" \
  "- Responsable de soporte: soporte_lab" \
  "- Usuario de pruebas: qa_tester" \
  "- Nota: revisar scripts de mantenimiento en /usr/local/bin/" \
  > /opt/corp_osint/directorio_interno.txt

printf '%s\n' \
  "Apuntes de laboratorio (simulados):" \
  "- Subred interna de pruebas: 192.168.56.0/24" \
  "- Host de respaldo de prueba: 192.168.56.20" \
  "- Recordatorio: no dejar archivos temporales en /tmp" \
  > /opt/corp_osint/notas_red.txt

printf '%s\n' \
  "Contactos internos simulados (Cyber Range):" \
  "- Admin sistemas (prueba): sysadmin-lab@corp.local" \
  "- Pseudo-admin respaldos (prueba): respaldos-ti@corp.local" \
  "- Mesa de soporte (prueba): helpdesk-lab@corp.local" \
  > /opt/corp_osint/contactos_internos.txt

chmod 755 /opt/corp_osint
chmod 644 /opt/corp_osint/*.txt
