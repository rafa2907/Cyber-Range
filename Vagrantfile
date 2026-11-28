# -*- mode: ruby -*-
# vi: set ft=ruby :

Vagrant.configure("2") do |config|
  # ---------------------------------------------------------------------------
  # NODO 1: GNU/Linux (Ubuntu 22.04) - Aloja servicios Docker y vulns de SO
  # ---------------------------------------------------------------------------
  config.vm.define "linux-target" do |linux|
    # bento/ubuntu-22.04 incluye VirtualBox Guest Additions preinstaladas y es muy estable
    linux.vm.box = "bento/ubuntu-22.04"
    linux.vm.hostname = "linux-target"

    # Red privada aislada entre nodos del cyber range
    linux.vm.network "private_network", ip: "192.168.56.10"

    linux.vm.provider "virtualbox" do |vb|
      vb.name = "cyberrange-linux-target"
      vb.memory = "2048"
      vb.cpus = 2
    end

    # Aprovisionamiento automático con script Bash
    linux.vm.provision "shell", path: "provision/linux/setup.sh"
  end

  # ---------------------------------------------------------------------------
  # NODO 2: Windows (Server / Cliente) - Vulns de Windows, SMB, PowerShell
  # Nota: La primera descarga de una box de Windows puede tardar varios minutos.
  # ---------------------------------------------------------------------------
  config.vm.define "windows-target" do |win|
    # Ejemplo de box pública de evaluación de Windows Server 2022:
    win.vm.box = "StefanScherer/windows_2022"
    win.vm.hostname = "windows-target"
    win.vm.communicator = "winrm"

    # Red privada aislada en la misma subred que Linux
    win.vm.network "private_network", ip: "192.168.56.20"

    win.vm.provider "virtualbox" do |vb|
      vb.name = "cyberrange-windows-target"
      vb.memory = "2048"
      vb.cpus = 2
    end

    # Aprovisionamiento automático con PowerShell
    win.vm.provision "shell", path: "provision/windows/setup.ps1"
  end
end
