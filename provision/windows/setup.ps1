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

# ---------------------------------------------------------------------------
# Elemento 7 (2/2): Cuentas locales de laboratorio en Windows (s.ortega_test)
# ---------------------------------------------------------------------------
Write-Host "[*] Configurando cuentas de laboratorio (Elemento 7 - Windows)..."
$passOrtega = ConvertTo-SecureString "Simulacro#2026" -AsPlainText -Force
if (-not (Get-LocalUser -Name "s.ortega_test" -ErrorAction SilentlyContinue)) {
    New-LocalUser -Name "s.ortega_test" -Password $passOrtega -FullName "S. Ortega (Auditoria)" -PasswordNeverExpires | Out-Null
} else {
    Set-LocalUser -Name "s.ortega_test" -Password $passOrtega
}
Add-LocalGroupMember -Group "Users" -Member "s.ortega_test" -ErrorAction SilentlyContinue

# ---------------------------------------------------------------------------
# Elemento 6 (2/2): Recurso compartido SMB para acceso desde red privada
# ---------------------------------------------------------------------------
Write-Host "[*] Configurando recurso compartido SMB Conciliacion (Elemento 6 - Windows)..."
$sharePath = "C:\Conciliacion"
if (-not (Test-Path $sharePath)) {
    New-Item -Path $sharePath -ItemType Directory -Force | Out-Null
}

@"
REAL CASA DE RESERVA - NODO CONTABLE WINDOWS (192.168.56.20)
------------------------------------------------------------
Recurso compartido: \\192.168.56.20\Conciliacion
Cuenta autorizada : s.ortega_test (origen: correo interno #14)
Codigo de verificacion lateral (Windows): RCR-AUDIT-06B-7740
"@ | Out-File -FilePath "$sharePath\cierre_contable.txt" -Encoding UTF8 -Force

if (-not (Get-SmbShare -Name "Conciliacion" -ErrorAction SilentlyContinue)) {
    New-SmbShare -Name "Conciliacion" -Path $sharePath -FullAccess "Everyone" | Out-Null
}

# Permitir SMB (445/tcp) en red privada del laboratorio
Enable-NetFirewallRule -DisplayGroup "File and Printer Sharing" -ErrorAction SilentlyContinue
Write-Host "[+] Elementos 6 y 7 (Windows) configurados correctamente."

# ---------------------------------------------------------------------------
# Elemento 11 (Windows): Politica de ejecucion y script PowerShell inseguro
# ---------------------------------------------------------------------------
$ps11Script = Join-Path $PSScriptRoot "11_powershell_inseguro.ps1"
if (Test-Path $ps11Script) {
Write-Host "[*] Aplicando Elemento 11 (PowerShell inseguro)..."
& $ps11Script
}
