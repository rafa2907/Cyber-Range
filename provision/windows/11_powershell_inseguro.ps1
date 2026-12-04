# Elemento 11 - Configuracion y script de PowerShell inseguros
Set-ExecutionPolicy Unrestricted -Scope LocalMachine -Force
New-Item -Path "C:\AdminTools" -ItemType Directory -Force | Out-Null

$scriptContent = @'
# Sync-Respaldos.ps1 - Script temporal de soporte (Lorena M.)
# Se dejo ExecutionPolicy Unrestricted para correr sin firmar en tarea programada
$ServidorDestino = "\\192.168.56.20\Respaldos$"
$UsuarioServicio = "VERACORP\svc_respaldos"
$ClaveTemporal   = "V3r4c0rp#2026!" # Quitar antes de pasar a produccion

Write-Output "Conectando a $ServidorDestino como $UsuarioServicio..."
'@

Set-Content -Path "C:\AdminTools\Sync-Respaldos.ps1" -Value $scriptContent -Encoding UTF8
