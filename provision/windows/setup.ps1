# Script de aprovisionamiento automático para windows-target
Write-Host "[+] Iniciando configuración de windows-target..."

# Desactivar firewall solo en la red privada si es necesario para pruebas controladas
# (O abrir puertos específicos para simular mala segmentación - Elemento 15)

# ---------------------------------------------------------------------------
# TODO: Agregar aquí vulnerabilidades de Windows:
# - Usuario señuelo con contraseña débil / por defecto (Elemento 7)
# - Recurso compartido SMB inseguro para movimiento lateral (Elemento 6)
# - Escalamiento de privilegios en Windows (Elemento 5)
# - Script de PowerShell inseguro / permisos débiles (Elemento 11)
# - Malware simulado inofensivo / EICAR o script controlado (Elemento 13)
# ---------------------------------------------------------------------------

Write-Host "[+] Aprovisionamiento de windows-target completado."
