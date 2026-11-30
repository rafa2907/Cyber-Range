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

#elemento 5- Escalamiento de Privilegios
#uso de vulnerabilidad de always install elevated
Write-Host "[*] Creando elemento 5"
$regPathHKLM = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Installer"
$regPathHKCU = "HKCU:\SOFTWARE\Policies\Microsoft\Windows\Installer"

# 1. Rama de maquina (HKLM)
if (-not (Test-Path $regPathHKLM)) {
    New-Item -Path $regPathHKLM -Force | Out-Null
}
New-ItemProperty -Path $regPathHKLM -Name "AlwaysInstallElevated" -Value 1 -PropertyType DWord -Force | Out-Null

# 2. Rama de usuario actual (HKCU)
if (-not (Test-Path $regPathHKCU)) {
    New-Item -Path $regPathHKCU -Force | Out-Null
}
New-ItemProperty -Path $regPathHKCU -Name "AlwaysInstallElevated" -Value 1 -PropertyType DWord -Force | Out-Null

Write-Host "[*] Creado Exitosamente"
