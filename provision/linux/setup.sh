#!/usr/bin/env bash
set -euo pipefail

echo "[+] Actualizando paquetes base e instalando dependencias..."
export DEBIAN_FRONTEND=noninteractive
apt-get update -y
apt-get install -y ca-certificates curl gnupg git net-tools

# Instalar Docker y Docker Compose plugin si no existen
if ! command -v docker &> /dev/null; then
  echo "[+] Instalando Docker Engine..."
  install -m 0755 -d /etc/apt/keyrings
  curl -fsSL https://download.docker.com/linux/ubuntu/gpg | gpg --dearmor -o /etc/apt/keyrings/docker.gpg
  chmod a+r /etc/apt/keyrings/docker.gpg

  echo \
    "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu \
    $(. /etc/os-release && echo "$VERSION_CODENAME") stable" | \
    tee /etc/apt/sources.list.d/docker.list > /dev/null

  apt-get update -y
  apt-get install -y docker-ce docker-ce-cli containerd.io docker-compose-plugin
fi

echo "[+] Levantando contenedores vulnerables desde /vagrant/docker..."
cd /vagrant/docker
docker compose up -d

# ---------------------------------------------------------------------------
# TODO: Agregar aquí vulnerabilidades de Sistema Operativo Linux:
# - Usuarios con contraseñas débiles / reutilizadas (Elemento 7)
# - Escalamiento de privilegios Linux: SUID, sudo mal configurado o cron (Elemento 5)
# - Script Bash inseguro (Elemento 11)
# - Binario vulnerable a Buffer Overflow (Elemento 10)
# - Backdoor / Rootkit educativo controlado (Elementos 8 y 9)
# - Configuración de logs centralizados / rsyslog
# ---------------------------------------------------------------------------

echo "[+] Aprovisionamiento de linux-target completado."
