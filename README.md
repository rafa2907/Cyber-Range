# Cyber Range — Proyecto Integrador de Pentesting

Entorno reproducible basado en **Infraestructura como Código (IaC)** con **Vagrant + VirtualBox + Docker**.
No se comparten archivos `.ova` ni VMs pesadas: todo se construye automáticamente desde este repositorio.

## Arquitectura del Cyber Range

- **Red privada aislada:** `192.168.56.0/24` (sin exposición a Internet).
- **Nodo 1 (`linux-target`):** `192.168.56.10` — Ubuntu 22.04 LTS (corre servicios vulnerables en Docker + vulnerabilidades de sistema operativo Linux).
- **Nodo 2 (`windows-target`):** `192.168.56.20` — Windows (vulnerabilidades de sistema operativo Windows, SMB, autenticación y escalamiento).

```text
cyber-range/
├── Vagrantfile                 # Orquestación de las 2 VMs y red privada
├── docker/
│   └── docker-compose.yml      # Servicios/apps vulnerables en contenedores (dentro de Linux)
├── provision/
│   ├── linux/setup.sh          # Configuración automática del nodo Linux
│   └── windows/setup.ps1       # Configuración automática del nodo Windows
└── docs/
    └── README.md               # Fichas técnicas, checklist NICE y reglas de compromiso
```

## Requisitos previos (en cada laptop y en la PC del laboratorio)

1. [VirtualBox](https://www.virtualbox.org/)
2. [Vagrant](https://developer.hashicorp.com/vagrant/install)
3. Git

## Uso rápido

```bash
# 1. Clonar el repositorio
git clone <URL_DE_TU_REPO>
cd cyber-range

# 2. Levantar todo el entorno automáticamente
vagrant up

# 3. Entrar por SSH al nodo Linux
vagrant ssh linux-target

# 4. Reaplicar cambios después de editar scripts o docker-compose.yml
vagrant provision

# 5. Destruir el entorno por completo
vagrant destroy -f
```

> **Nota para el día de la evaluación:** Si en el laboratorio no hay buen acceso a Internet, llevar las Vagrant boxes descargadas en una memoria USB (`vagrant box add`).

## Reparto de los 16 Elementos Mínimos (Sección 12)

| # | Categoría | Dónde va | Responsable | Estado |
|---|-----------|----------|-------------|--------|
| 1 | Datos para OSINT interno | `docker/` / `provision/linux/` | Por asignar | Pendiente |
| 2 | Vulnerabilidades web (2) | `docker/` (contenedores) | Por asignar | Pendiente |
| 3 | Inyección de código (2) | `docker/` (contenedores) | Por asignar | Pendiente |
| 4 | Aplicaciones con CVE (2) | `docker/` (contenedores) | Por asignar | Pendiente |
| 5 | Escalamiento de privilegios (2) | `provision/linux/` y `provision/windows/` | Por asignar | Pendiente |
| 6 | Movimiento lateral (2) | `provision/linux/` y `provision/windows/` | Por asignar | Pendiente |
| 7 | Vulnerabilidades de autenticación (2) | `provision/linux/` y `provision/windows/` | Por asignar | Pendiente |
| 8 | Backdoor (1) | `provision/linux/` o `windows/` | Por asignar | Pendiente |
| 9 | Rootkit educativo (1) | `provision/linux/` | Por asignar | Pendiente |
| 10 | Buffer overflow (1) | `provision/linux/` | Por asignar | Pendiente |
| 11 | PowerShell / Bash inseguros (2) | `provision/windows/` y `linux/` | Por asignar | Pendiente |
| 12 | Aplicación vulnerable a DoS (1) | `docker/` (contenedor) | Por asignar | Pendiente |
| 13 | Malware simulado inofensivo (1) | `provision/windows/` o `linux/` | Por asignar | Pendiente |
| 14 | Ingeniería social (elementos) | `docker/` (correo/sitio interno) | Por asignar | Pendiente |
| 15 | Vulnerabilidad de red (1) | `Vagrantfile` / `provision/` | Por asignar | Pendiente |
| 16 | Vulnerabilidad física / hardware (1) | Hardware + Passthrough/Bridge en PC física | Equipo | En progreso |
