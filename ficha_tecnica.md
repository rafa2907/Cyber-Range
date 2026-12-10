# Ficha Técnica del Cyber Range — Real Casa de Reserva (`rcr.intra`)

> Documento vivo alineado a las Secciones **6**, **11.1** y **12** de `ProyectoIntegrador_Pentesting_2026.pdf`. Entorno 100% ficticio de uso exclusivo académico.

---

## 1. Tipología del Cyber Range (Marco NICE — Sección 6)

- **Tipo:** **Híbrido** (máquinas virtuales en VirtualBox + contenedores Docker en red privada aislada + prototipo de hardware físico en laboratorio).
- **Componentes técnicos (NICE):**
  - **Capa de orquestación:** `Vagrantfile`, scripts modulares (`provision/`) y `docker-compose.yml`.
  - **Infraestructura subyacente:** Equipo físico local / laboratorio.
  - **Capa de virtualización:** VirtualBox + Docker Engine (en `linux-target`).
  - **Infraestructura objetivo:** `linux-target` (`192.168.56.10`) y `windows-target` (`192.168.56.20`) bajo el dominio interno ficticio **`rcr.intra`**.

---

## 2. Inventario de Nodos y Puertos Reservados (Sección 11.1)

### Nodo 1: `linux-target` (`192.168.56.10` / `intranet.rcr.intra`)
- **Sistema Operativo:** Ubuntu 22.04 LTS (`bento/ubuntu-22.04`)
- **Logs ubicados en:** `/var/log/auth.log`, `/var/log/syslog`, `/var/log/cyberrange/rsyncd.log`, `docker compose logs`.
- **Procedimiento de reseteo:** `vagrant destroy -f linux-target && vagrant up linux-target` (o snapshot en VirtualBox).

| Puerto | Servicio / Contenedor | Elemento (Secc. 12) | Estado |
|---|---|---|---|
| `22/tcp` | OpenSSH | #7 Autenticación | Implementado |
| `80/tcp` | `rcr-web-intranet` (Portal `rcr.intra` + `robots.txt`) | Base / Reconocimiento | Implementado |
| `873/tcp` | `rsyncd` (`conciliacion_bak`, sin cifrado) | #15 Vulnerabilidad de red | Implementado |
| `8081/tcp` | `rcr-cmd-injection` (Diagnóstico ICMP con filtro parcial) | #3 Inyección de código (1/2) | Implementado |
| `8082/tcp` | Reservado: Vulnerabilidades web (compañeros) | #2 Web (2) | Implementado |
| `8083/tcp` | `rcr-ssti-recibos` (Previsualizador Jinja2 — CWE-1336) | #3 Inyección de código (2/2) | Implementado |
| `8084/tcp` | `rcr-apache-legacy` (`httpd:2.4.49`, CVE-2021-41773) | #4 CVE (1/2) | Implementado |
| `8085/tcp` | `rcr-grafana-legacy` (`grafana:8.2.6`, CVE-2021-43798) | #4 CVE (2/2) | Implementado |
| `8086/tcp` | `rcr-dos-reportes` (Generador de reportes — DoS por carga) | #12 DoS | Implementado |
| `8087/tcp` | `rcr-mensajeria-interna` (Inspección `.eml` simulado) | #14 Ingeniería social | Implementado |
| `8088/tcp` | `rcr-dos-banca` (Banca en línea — DoS visual) | #12 DoS (versión visual) | Implementado |

### Nodo 2: `windows-target` (`192.168.56.20` / `boveda-win.rcr.intra`)
- **Sistema Operativo:** Windows Server 2022 (`StefanScherer/windows_2022`)
- **Logs ubicados en:** Visor de Eventos de Windows (`Security`, `System`, `Microsoft-Windows-PowerShell/Operational`, `Microsoft-Windows-TaskScheduler/Operational`).
- **Procedimiento de reseteo:** `vagrant destroy -f windows-target && vagrant up windows-target` (o snapshot en VirtualBox).

| Puerto | Servicio / Recurso | Elemento (Secc. 12) | Estado |
|---|---|---|---|
| `135/tcp` | RPC Endpoint Mapper | Base / Reconocimiento | Por defecto (Windows) |
| `139/tcp` | NetBIOS Session Service | Base / Reconocimiento | Por defecto (Windows) |
| `445/tcp` | SMB — recurso `Conciliacion` (`FullAccess` a `Everyone`, archivo `cierre_contable.txt`, folio `RCR-AUDIT-06B-7740`) | #6 Movimiento lateral (2/2) | Implementado |
| `3389/tcp` | RDP | #7 Autenticación | No habilitado en el provisioning actual |
| `5985/tcp` | WinRM (HTTP) | Orquestación (comunicador de Vagrant) | Infraestructura |

**Elementos no orientados a red (registro / sistema de archivos):**

| Mecanismo | Ubicación | Elemento (Secc. 12) | Estado |
|---|---|---|---|
| `AlwaysInstallElevated = 1` (`HKLM` + `HKCU`) | `...\Policies\Microsoft\Windows\Installer` | #5 Escalamiento de privilegios (2/2) | Implementado ⚠️ |
| Cuenta local `s.ortega_test` (`Simulacro#2026`, grupo `Users`) | SAM local | #7 Autenticación (2/2) | Implementado |
| `ExecutionPolicy Unrestricted` + `Sync-Respaldos.ps1` (credencial `VERACORP\svc_respaldos` / `V3r4c0rp#2026!` en texto claro) | `C:\AdminTools\` | #11 PowerShell inseguro | Parcial ⚠️ |

> **Notas de verificación (hallazgos del código actual):**
> - ⚠️ **#5 (AlwaysInstallElevated):** la clave en `HKCU` se escribe para la cuenta de Vagrant, no para `s.ortega_test` (el atacante), y esa cuenta solo pertenece al grupo `Users` sin sesión interactiva (RDP/WinRM). Revisar para que el escalamiento sea realmente aprovechable.
> - ⚠️ **#11 (PowerShell inseguro):** `setup.ps1` invoca `11_powershell_inseguro.ps1` vía `$PSScriptRoot`, ruta que no existe cuando Vagrant copia el script a una carpeta temporal. Usar la ruta montada `C:\vagrant\provision\windows\11_powershell_inseguro.ps1`.
> - La ficha (Sección 4) describe el escalamiento Windows como la tarea programada `RCR-Sync-Tasas` en `C:\BankRCR\Scripts`, pero el código implementa `AlwaysInstallElevated`. Conviene unificar documentación y código.

---

## 3. Cuentas de Laboratorio y Flujo Encadenado (Dificultad Progresiva)

| Fase | Hallazgo / Servicio | Qué aporta a la siguiente fase | Código de Evidencia |
|---|---|---|---|
| 1. Reconocimiento (`:80`) | Portal institucional y `/robots.txt` | Formato de cuentas (`m.velazquez`) y pista de respaldo `rsync` | — |
| 2. Red (`:873/tcp`) | Módulo `rsync` abierto (`conciliacion_bak`) | Revela la ruta interna `/var/www/config/enlace_atm.ini` del puerto `8081` | `RCR-AUDIT-15-7820` |
| 3. Inyección (`:8081/tcp`) | Validación regex IPv4 incompleta (`CWE-78`) | Lectura de `/var/www/config/enlace_atm.ini` con credencial de `svc_enlace` | `RCR-CTRL-03A-9941` |
| 4. Autenticación (`:22/tcp`) | Reutilización de credencial en SSH (`svc_enlace`) | Acceso local a `/home/svc_enlace/auditoria/bitacora_conciliacion.log` | `RCR-AUDIT-07-4410` |

| Nodo / Servicio | Rol simulado | Usuario | Credencial configurada | CWE asociado |
|---|---|---|---|---|
| `linux-target` (SSH) | Coordinación técnica | `m.velazquez` | `Reserva2026` | CWE-521 (política débil predecible) |
| `linux-target` (SSH) | Cuenta de servicio | `svc_enlace` | `Enlace#RCR_904` | CWE-256 / Reutilización desde archivo `.ini` |

---

## 4. Detalle Técnico y Validación (Sección 12)

### Elemento #15: Servicio de red mal segmentado y sin cifrado (`rsyncd` en `873/tcp`)
- **Archivo IaC:** `provision/linux/modules/15_red.sh`
- **CWE:** CWE-284 (*Improper Access Control*) y CWE-319 (*Cleartext Transmission*)
- **Justificación pedagógica:** Sustituye el cliché de FTP anónimo por un demonio de respaldos `rsync` expuesto en la subred interna, frecuente en servidores Linux mal segmentados.
- **Verificación de laboratorio:**
  1. Detectar el puerto `873/tcp` con `nmap -sV -p 80,873,8081 192.168.56.10`.
  2. Listar módulos disponibles: `rsync rsync://192.168.56.10/`
  3. Descargar los archivos del módulo `conciliacion_bak` y verificar la transmisión en claro en Wireshark.
- **Mitigación:** Restringir `hosts allow`, exigir túnel SSH para `rsync` y deshabilitar listado público de módulos.

### Elemento #3 (1/2): Validación incompleta de entrada en diagnóstico ICMP (`8081/tcp`)
- **Archivo IaC:** `docker/apps/cmd-injection/src/index.php`
- **CWE:** CWE-78 (*OS Command Injection*) y CWE-185 (*Incorrect Regular Expression*)
- **Justificación pedagógica:** Incluye una lista de bloqueo de metacaracteres clásicos (`;`, `&`, `|`, espacios) y una expresión regular IPv4 sin ancla de fin de cadena (`\z`), exigiendo analizar cómo se procesan saltos de línea codificados (`%0a`) y tabuladores (`%09`) en la URL.
- **Mitigación:** Validar estrictamente con `filter_var($target, FILTER_VALIDATE_IP)` y evitar invocar `shell_exec()`.

### Elemento #3 (2/2): Evaluación insegura de plantillas del lado del servidor (`8083/tcp`)
- **Archivo IaC:** `docker/apps/ssti-recibos/app.py`
- **CWE:** CWE-1336 (*Improper Neutralization of Special Elements Used in a Template Engine*) y CWE-94
- **Justificación pedagógica:** Muestra cómo interpolar texto del usuario antes de llamar a `render_template_string()` en Flask/Jinja2 permite evaluar expresiones de plantilla y exponer variables internas de `config` (`RCR-AUDIT-03B-6102`).
- **Mitigación:** Pasar el dato únicamente como argumento de contexto (`render_template_string(PLANTILLA, concepto=concepto)`) sin concatenarlo ni reemplazarlo en la cadena base.

### Elemento #7 (1/2): Reutilización de credenciales de servicio y política débil (`22/tcp`)
- **Archivo IaC:** `provision/linux/modules/07_auth.sh`
- **CWE:** CWE-521 y CWE-256
- **Justificación pedagógica:** Encadena la exposición de secretos en archivos de configuración de aplicación (`enlace_atm.ini`) con el acceso administrativo SSH del servidor subyacente.
- **Mitigación:** Autenticación SSH exclusiva por llave pública, rotación de secretos mediante bóveda/variables de entorno y separación de cuentas por servicio.

### Elemento #6 (1/2): Movimiento lateral mediante llave SSH con permisos excesivos
- **Archivo IaC:** `provision/linux/modules/06_lateral.sh`
- **CWE:** CWE-732 (*Incorrect Permission Assignment for Critical Resource*)
- **Justificación pedagógica:** Desde la sesión de `svc_enlace`, la enumeración de `/opt/respaldos_red` permite localizar una llave SSH legible (`644`), copiarla ajustando permisos (`600`) y pivotar hacia `m.velazquez` (`RCR-AUDIT-06A-5521`).
- **Mitigación:** Restringir permisos de llaves privadas (`600`), eliminar copias en directorios compartidos y auditar `authorized_keys`.

### Elemento #10: Desbordamiento controlado de arreglo en pila (`CWE-120`)
- **Archivo IaC:** `provision/linux/modules/10_memoria.sh` (`/opt/rcr_bin/validador_lote`)
- **CWE:** CWE-120 (*Buffer Copy without Checking Size of Input*)
- **Justificación pedagógica:** Programa didáctico en C donde un arreglo de 16 caracteres contiguo al campo `sello` en la misma estructura demuestra de forma segura cómo `strcpy()` sobrescribe memoria adyacente al colocar 16 caracteres seguidos de `RCR1` (`RCR-AUDIT-10-3309`).
- **Mitigación:** Sustituir `strcpy()` por `snprintf()` validando longitud máxima y compilar con `-fstack-protector-strong`.

### Elemento #14: Análisis documental de correo retenido y exposición simulada (`8087/tcp`)
- **Archivo IaC:** `docker/apps/mensajeria-interna/` (`aviso_token_04.eml`)
- **CWE:** CWE-290 (*Authentication Bypass by Spoofing*) y CWE-200
- **Justificación pedagógica:** Permite inspeccionar cabeceras reales de un mensaje retenido (`SPF: softfail`, `Reply-To` discrepante hacia dominio externo simulado y credencial temporal expuesta en texto claro, folio `RCR-AUDIT-14-8812`).
- **Mitigación:** Configurar políticas `SPF -all`, `DKIM` y `DMARC` en modo `reject`, además de programas periódicos de concientización interna.

### Elemento #8: Servicio persistente documentado y detectable (`4444/tcp`)
- **Archivo IaC:** `provision/linux/modules/08_persistencia.sh` (`/etc/systemd/system/rcr-audit-sync.service`)
- **Justificación pedagógica:** Servicio `systemd` controlado que escucha en el puerto `4444/tcp` y responde únicamente con un banner de auditoría (`RCR-AUDIT-08-2190`). Es completamente detectable con `ss -tulpn` y `systemctl status rcr-audit-sync`.
- **Mitigación:** Auditar periódicamente unidades `systemd` activas y puertos en escucha no autorizados.

### Elemento #9: Demostración educativa controlada de ocultamiento (`LD_PRELOAD`)
- **Archivo IaC:** `provision/linux/modules/09_ocultamiento_edu.sh` (`/opt/rcr_edu/control_demo.sh`)
- **Justificación pedagógica:** Librería compartida inofensiva en espacio de usuario que oculta únicamente el archivo de prueba `rcr_oculto_demo.txt` al activarse con permisos de docente (`sudo /opt/rcr_edu/control_demo.sh activar`). Se detecta inspeccionando `/etc/ld.so.preload` o `ldd /bin/ls` (`RCR-AUDIT-09-5104`).
- **Mitigación:** Monitorear `/etc/ld.so.preload`, verificar integridad de binarios del sistema y restringir privilegios `root`.

### Elemento #4 (1/2 y 2/2): Aplicaciones con CVE documentada (`8084/tcp` y `8085/tcp`)
- **Archivo IaC:** `docker/docker-compose.yml` (`httpd:2.4.49` y `grafana/grafana:8.2.6`)
- **Referencias NVD/CVSS:**
  - `CVE-2021-41773` (Apache HTTP Server `2.4.49`, `CWE-22`, CVSS v3.1: `7.5 HIGH`) — Mitigación: actualizar a Apache `>= 2.4.51` y restringir `<Directory />`.
  - `CVE-2021-43798` (Grafana `8.2.6`, `CWE-22`, CVSS v3.1: `7.5 HIGH`) — Mitigación: actualizar a Grafana `>= 8.3.1` y aislar paneles de monitoreo en red administrativa.

### Elementos #6 (2/2) y #7 (2/2) en Windows (`192.168.56.20`)
- **Archivo IaC:** `provision/windows/setup.ps1`
- **CWE:** CWE-284 (*Improper Access Control* en SMB) y CWE-521 / Reutilización de credenciales (`s.ortega_test` proveniente del correo interno `#14`).
- **Verificación de laboratorio:** Desde Linux o el host, listar y acceder al recurso compartido `\\192.168.56.20\Conciliacion` con `smbclient` usando `s.ortega_test` (`Simulacro#2026`) y leer `cierre_contable.txt` (`RCR-AUDIT-06B-7740`).
- **Mitigación:** Deshabilitar acceso `Everyone` en recursos SMB, aplicar principio de mínimo privilegio por grupo y rotar cuentas de simulacro.

### Elemento #12: Aplicación vulnerable a DoS por consumo incontrolado de recursos (`8086/tcp`)
- **Archivo IaC:** `docker/apps/dos-reportes/` (versión simple, `8086`, endpoint `/reporte?folios=N`) y `docker/apps/dos-banca/` (versión visual "Banca en línea", `8088`, endpoint `/estado_cuenta?meses=N`)
- **CWE:** CWE-400 (*Uncontrolled Resource Consumption*), CWE-770 (*Allocation of Resources Without Limits*) y CWE-834 (*Excessive Iteration*)
- **Justificación pedagógica:** Servicio HTTP de un solo hilo cuyo endpoint `/reporte?folios=N` ejecuta trabajo proporcional a `N` sin validación ni timeout; una sola petición con `N` grande, o varias concurrentes, niegan el servicio a usuarios legítimos (línea base ~0.009 s frente a ~5 s bajo ataque).
- **Verificación de laboratorio:**
  1. Línea base: `curl http://192.168.56.10:8086/reporte?folios=5` responde al instante.
  2. Amplificación: `curl "http://192.168.56.10:8086/reporte?folios=1500" &` y luego `time curl http://192.168.56.10:8086/` tarda varios segundos.
  3. Inundación: 10 peticiones concurrentes con `folios=1500` dejan el portal sin responder (~1 min).
- **Mitigación:** Servir con múltiples hilos/workers, validar y limitar `folios` (rechazar fuera de rango con 400), fijar timeout por petición y aplicar rate limiting más límites de CPU/memoria del contenedor.
- **Ficha completa (Google Doc):** https://docs.google.com/document/d/1uqpFiDojlrH7bessYe7tgBC4681HpSDwPx-ShGh1lq4/edit


### Elemento #13: Malware simulado inofensivo (troyano/ransomware bancario, sin propagación)
- **Archivo IaC:** `provision/linux/modules/13_malware_sim.sh` (+ payload en `provision/linux/modules/assets/`)
- **Técnicas (MITRE ATT&CK):** T1053.003 (persistencia vía cron), T1564.001 (archivos ocultos), T1071 (C2 / beacon simulado)
- **Justificación pedagógica:** Ejemplar que imita un troyano bancario con gesto tipo ransomware: muestra un "atraco" gráfico (`atraco_rcr.html`) donde el saldo pasa de la bóveda al atacante, y deja rastros. No cifra, no borra, no exfiltra, no usa red real y no se propaga; todo es reversible.
- **IOCs:** directorio `/opt/rcr_muestra/`; ejemplar `atraco_rcr.sh` (SHA-256 `9a49eb2335ae4c01b8d4b7c0606545ebdd1fe668c46c3ff2aa4f4622ddea9625`); marca oculta `.rcr_infectado`; persistencia `/etc/cron.d/rcr_simulacion`; firmas en `/var/log/rcr_muestra.log`; archivo EICAR `eicar_test.com`.
- **Detección:** `ls -la /opt/rcr_muestra`; `cat /etc/cron.d/rcr_simulacion`; `grep rcr-muestra /var/log/rcr_muestra.log`; `sha256sum /opt/rcr_muestra/atraco_rcr.sh`.
- **Detección por firma (antivirus):** `clamscan -r /opt/rcr_muestra` detecta `eicar_test.com` como Eicar-Test-Signature.
- **Mitigación / reseteo:** `rm -rf /opt/rcr_muestra /etc/cron.d/rcr_simulacion`; en el laboratorio, reconstruir el nodo con Vagrant restablece el estado limpio.


### Elemento #5 1/2 Linux: Elevacion de Privilegios (Escalamiento local por tarea cron con permisos debiles)
- **Archivo IaC:** `provision/linux/modules/05_escPriv.sh` 
- **Técnicas (MITRE ATT&CK):** T1053.003 (Scheduled Task/Job: Cron)
- **Justificación pedagógica:** Demuestra el riesgo de que un trabajo programado en `/etc/cron.d/rcr_tareas` ejecutado como `root` (`*/2 * * * * root /opt/tareasRCR/scripts/tasas.sh`) invoque un script con permisos `777` escribible por usuarios sin privilegios, contrastando con tareas legítimas aisladas (`respaldo.sh` y `telemetria.sh` bajo `nobody` con `700`) y reforzando el uso de propiedad `root:root`, permisos restrictivos y reconstrucción limpia.
- **IOCs:** tarea en `/etc/cron.d/rcr_tareas`; script vulnerable `/opt/tareasRCR/scripts/tasas.sh` con permisos `777`; directorios `/opt/tareasRCR/scripts` y `/var/log/tareas`; logs en `/var/log/tareas/tasas.log`, `/var/log/tareas/respaldo.log` y `/var/log/tareas/telemetria.log`.
- **Detección:** `cat /etc/cron.d/rcr_tareas`; `ls -la /opt/tareasRCR/scripts /var/log/tareas`; `grep CRON /var/log/syslog` o `journalctl -u cron`.
- **Detección por integridad / auditoría:** `stat -c "%a %U:%G %n" /opt/tareasRCR/scripts/*.sh` para detectar permisos `777` o archivos modificables por cualquier usuario.
- **Mitigación / reseteo:** `chmod 700 /opt/tareasRCR/scripts/tasas.sh` (o `rm -f /etc/cron.d/rcr_tareas`); en el laboratorio, reconstruir el nodo con Vagrant restablece el estado limpio.

### Elemento #5 2/2: Escalamiento local por tarea programada con permisos débiles (Scheduled Task/Job: Scheduled Task — T1053.005)
- **Archivo IaC:** `provision/windows/modules/setup.ps1`
- **Técnicas (MITRE ATT&CK):** T1053.005 (Scheduled Task/Job: Scheduled Task)
- **Justificación pedagógica:** Muestra el riesgo de que una tarea programada en Windows ejecutada como `NT AUTHORITY\SYSTEM` invoque un script o binario con permisos débiles (`ACL` modificable por usuarios sin privilegios), reforzando la auditoría de permisos (`icacls`) y el endurecimiento de tareas administrativas.
- **IOCs:** tarea programada `RCR-Sync-Tasas`; script o ejecutable objetivo `C:\BankRCR\Scripts\tasas.ps1` con permisos de escritura amplios; directorio `C:\BankRCR\Scripts`; registros en el Visor de eventos (`Microsoft-Windows-TaskScheduler/Operational` y `Security`).
- **Detección:** `schtasks /query /fo LIST /v /tn "RCR-Sync-Tasas"`; `icacls "C:\BankRCR\Scripts\tasas.ps1"`; revisión de eventos del Programador de tareas en Event Viewer.
- **Detección por integridad / auditoría:** `icacls "C:\BankRCR\Scripts\*.ps1"` para detectar permisos `BUILTIN\Users:(F)` o `(M)` o cuentas no privilegiadas con acceso de escritura.
- **Mitigación / reseteo:** `icacls "C:\BankRCR\Scripts\tasas.ps1" /inheritance:r /grant:r "NT AUTHORITY\SYSTEM:(F)" "BUILTIN\Administrators:(F)"` o `schtasks /delete /tn "RCR-Sync-Tasas" /f`; en el laboratorio, reconstruir el nodo con Vagrant restablece el estado limpio.
