#!/usr/bin/env bash
set -euo pipefail

echo "[+] Actualizando paquetes base e instalando dependencias..."
export DEBIAN_FRONTEND=noninteractive
apt-get update -y
apt-get install -y ca-certificates curl gnupg git net-tools rsyslog build-essential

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

# Permitir que el usuario vagrant ejecute docker sin sudo
id vagrant &>/dev/null && usermod -aG docker vagrant || true

echo "[+] Ejecutando módulos de aprovisionamiento Linux..."
MODULES_DIR="/vagrant/provision/linux/modules"
if [ -d "$MODULES_DIR" ]; then
  for module in "$MODULES_DIR"/*.sh; do
    [ -e "$module" ] || continue
    echo "[+] Ejecutando módulo: $(basename "$module")"
    bash "$module"
  done
fi

echo "[+] Levantando contenedores vulnerables desde /vagrant/docker..."
cd /vagrant/docker
docker compose up -d --build --force-recreate

echo "[+] Aprovisionamiento de linux-target completado."
