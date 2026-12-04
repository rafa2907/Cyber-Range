Set-ExecutionPolicy Unrestricted -Scope LocalMachine -Force
New-Item -Path "C:\LabScripts" -ItemType Directory -Force
Set-Content -Path "C:\LabScripts\backup_prueba.ps1" -Value '# PRUEBA LAB - NO USAR EN PROD: TokenPrueba=LabPass123'
# elemento 11 - Script de PowerShell inseguro
# permisos debiles
Write-Host "[*] Creando elemento 11 (PowerShell inseguro)"
Set-ExecutionPolicy Unrestricted -Scope LocalMachine -Force
New-Item -Path "C:\LabScripts" -ItemType Directory -Force
Set-Content -Path "C:\LabScripts\backup_prueba.ps1" -Value '# PRUEBA LAB - NO USAR EN PROD: TokenPrueba=LabPass123'
Write-Host "[*] Elemento 11 creado exitosamente"
