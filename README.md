# Cyber Range: Real Casa de Reserva (`rcr.intra`) — Proyecto Integrador de Pentesting

Entorno reproducible basado en **Infraestructura como Código (IaC)** con **Vagrant + VirtualBox + Docker**.
No se comparten archivos `.ova` ni VMs: todo se construye desde este repositorio.
Escenario ficticio de auditoría de seguridad sobre la institución simulada **Real Casa de Reserva** (`rcr.intra`).

> **Aviso ético:** Todos los datos, cuentas y servicios son 100% ficticios para uso exclusivo en laboratorio controlado (Sección 8).

## Arquitectura del Cyber Range

- **Red privada aislada:** `192.168.56.0/24` (sin exposición a Internet).
- **Nodo 1 (`linux-target`):** `192.168.56.10` — Ubuntu 22.04 LTS (`intranet.rcr.intra`, contenedores Docker + vulnerabilidades de SO Linux).
- **Nodo 2 (`windows-target`):** `192.168.56.20` — Windows Server 2022 (`boveda-win.rcr.intra`, vulnerabilidades de SO Windows, SMB, autenticación y escalamiento).

```text
cyber-range/
├── Vagrantfile                        # Orquestación de las 2 VMs y red privada
├── docker/
│   ├── docker-compose.yml             # Servicios/apps vulnerables en contenedores
│   └── apps/                          # Código fuente de apps vulnerables propias
├── provision/
│   ├── linux/
│   │   ├── setup.sh                   # Script principal Linux (instala Docker y ejecuta modules/)
│   │   └── modules/                   # Módulos separados por elemento para evitar conflictos en Git
│   └── windows/
│       └── setup.ps1                  # Configuración automática del nodo Windows
└── docs/
    ├── README.md
    └── ficha_tecnica.md               # Ficha técnica (11.1), tabla de puertos, flags y PoCs
```

## Requisitos previos (en cada laptop y en la PC del laboratorio)

1. [VirtualBox](https://www.virtualbox.org/)
2. [Vagrant](https://developer.hashicorp.com/vagrant/install)
3. Git

> **Si tienes poco espacio en `/home`:** Configura Vagrant y VirtualBox para guardar las imágenes y VMs en otra ruta (ej. `/home/rafa/datos/`) antes de correr `vagrant up`:
> ```bash
> mkdir -p /home/rafa/datos/vagrant.d /home/rafa/datos/VirtualBox-VMs
> export VAGRANT_HOME=/home/rafa/datos/vagrant.d
> VBoxManage setproperty machinefolder /home/rafa/datos/VirtualBox-VMs
> ```

## Uso rápido

```bash
# 1. Clonar el repositorio
git clone <URL_DE_TU_REPO>
cd cyber-range

# 2. Levantar solo Linux primero (recomendado para probar rápido)
vagrant up linux-target

# 3. Entrar por SSH al nodo Linux
vagrant ssh linux-target

# 4. Reaplicar cambios después de editar scripts o docker-compose.yml
vagrant provision linux-target

# 5. Destruir el entorno por completo
vagrant destroy -f
```

## Reparto y Avance de los 16 Elementos Mínimos (Sección 12)

| # | Categoría | Dónde va / Puerto | Responsable | Estado |
|---|---|---|---|---|
| 1 | Datos para OSINT interno | `provision/linux/modules/01_osint_interno.sh` | Compañeros | Implementado |
| 2 | Vulnerabilidades web (2) | `provision/linux/modules/web.sh` (`8082`) | Compañeros | 1/2 Implementado (falta 2ª web) |
| 3 | Inyección de código (2) | `docker/` (`8081`, `8083`) | Rafa | 2/2 Implementado (`8081`, `8083`) |
| 4 | Aplicaciones con CVE (2) | `docker/` (`8084`, `8085`) | Por asignar | Implementado (`8084`, `8085`) |
| 5 | Escalamiento de privilegios (2) | `provision/linux/modules/05_escPriv.sh` y `windows/setup.ps1` | Compañeros | 2/2 Implementado (cron Linux + AlwaysInstallElevated Win) |
| 6 | Movimiento lateral (2) | `provision/linux/modules/06_lateral.sh` y `windows/setup.ps1` | Rafa | 2/2 Implementado (SSH Linux + SMB Win) |
| 7 | Vulnerabilidades de autenticación (2) | `provision/linux/modules/07_auth.sh` y `windows/setup.ps1` | Rafa | 2/2 Implementado (Linux + `s.ortega_test` Win) |
| 8 | Backdoor (1) | `provision/linux/modules/08_persistencia.sh` (`4444/tcp`) | Rafa | Implementado |
| 9 | Rootkit educativo (1) | `provision/linux/modules/09_ocultamiento_edu.sh` (LD_PRELOAD) | Rafa | Implementado |
| 10 | Buffer overflow (1) | `provision/linux/modules/10_memoria.sh` | Rafa | Implementado |
| 11 | PowerShell / Bash inseguros (2) | `provision/linux/modules/11_bash_inseguro.sh` y `windows/11_powershell_inseguro.ps1` | Compañeros | Implementado ⚠️ (ver problemas conocidos) |
| 12 | Aplicación vulnerable a DoS (1) | `docker/` (`8086`, `8088`) | Compañeros | Implementado (`8086`, `8088`) |
| 13 | Malware simulado inofensivo (1) | `provision/linux/modules/13_malware_sim.sh` | Compañeros | Implementado (EICAR + atraco) |
| 14 | Ingeniería social (elementos) | `docker/` (`8087`) | Rafa | Implementado (`8087`) |
| 15 | Vulnerabilidad de red (1) | `provision/linux/modules/15_red.sh` (`873/tcp`) | Rafa | Implementado |
| 16 | Vulnerabilidad física / hardware (1) | PicoSwiss (BadUSB) + estación física | Equipo | Implementado (ficha en reporte) |

### Problemas conocidos (pendientes de corregir en el código)

- **Conflicto en el puerto 80:** `provision/linux/modules/web.sh` instala Apache escuchando en `80/tcp`, lo que choca con el contenedor `rcr-web-intranet` (`80:80`) al levantar `docker compose`.
- **Elemento #11 (Windows):** `setup.ps1` invoca `11_powershell_inseguro.ps1` vía `$PSScriptRoot`, ruta que no existe cuando Vagrant copia el script; usar `C:\vagrant\provision\windows\...`.
- **Elemento #4 (Apache):** la imagen `httpd:2.4.49` tal cual no es explotable (trae `Require all denied` y sin `mod_cgi`); requiere ajustar `httpd.conf` para reproducir CVE-2021-41773.
- **Elemento #2 (web):** sólo hay 1 de las 2 vulnerabilidades web requeridas.
