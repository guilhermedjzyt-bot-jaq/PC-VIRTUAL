#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
[ -f vm.conf ] && source ./vm.conf
: "${VM_RAM_MB:=2048}" "${VM_CPUS:=2}" "${VM_DISK_GB:=32}"
: "${VM_IMAGE_URL:=https://cloud.debian.org/images/cloud/bookworm/latest/debian-12-generic-arm64.qcow2}"
: "${VM_IMAGE_NAME:=debian-arm64.qcow2}" "${VM_DISK_NAME:=dkzyt-virtual-pc.qcow2}"
echo "[DKZYT] Instalando dependências Termux..."
pkg update -y
pkg install -y qemu-system-aarch64-headless qemu-utils wget curl openssh
mkdir -p "$HOME/dkzyt-vm"/{seed,logs}
cd "$HOME/dkzyt-vm"
if [ ! -f "$VM_IMAGE_NAME" ]; then
  echo "[DKZYT] Baixando imagem Debian ARM64..."
  wget -O "$VM_IMAGE_NAME.part" "$VM_IMAGE_URL"
  mv "$VM_IMAGE_NAME.part" "$VM_IMAGE_NAME"
fi
if [ ! -f "$VM_DISK_NAME" ]; then
  qemu-img convert -p -f qcow2 -O qcow2 "$VM_IMAGE_NAME" "${VM_DISK_NAME}.tmp"
  qemu-img resize "${VM_DISK_NAME}.tmp" "${VM_DISK_GB}G"
  mv "${VM_DISK_NAME}.tmp" "$VM_DISK_NAME"
fi
if [ ! -f "$HOME/dkzyt-vm/id_ed25519" ]; then
  ssh-keygen -t ed25519 -N "" -f "$HOME/dkzyt-vm/id_ed25519" -C dkzyt-virtual-pc
fi
PUBKEY="$(cat "$HOME/dkzyt-vm/id_ed25519.pub")"
cat > seed/meta-data <<'META'
instance-id: dkzyt-virtual-pc
local-hostname: dkzyt-pc
META
cat > seed/user-data <<USERDATA
#cloud-config
hostname: dkzyt-pc
manage_etc_hosts: true
users:
  - default
  - name: dkzyt
    gecos: DKZYT User
    groups: [sudo, adm, audio, video, plugdev, users]
    sudo: ["ALL=(ALL) NOPASSWD:ALL"]
    shell: /bin/bash
    lock_passwd: true
    ssh_authorized_keys:
      - ${PUBKEY}
ssh_pwauth: false
package_update: true
package_upgrade: true
packages:
  - xfce4
  - xfce4-goodies
  - dbus-x11
  - tigervnc-standalone-server
  - tigervnc-common
  - firefox-esr
  - git
  - python3
  - python3-pip
  - python3-venv
  - nodejs
  - npm
  - docker.io
  - curl
  - wget
  - nmap
  - htop
  - unzip
  - zip
  - build-essential
  - sudo
  - thunar
  - xfce4-terminal
  - network-manager
runcmd:
  - [bash, -lc, "mkdir -p /home/dkzyt/.vnc"]
  - [bash, -lc, "printf '#!/bin/sh\\nstartxfce4\\n' > /home/dkzyt/.vnc/xstartup"]
  - [bash, -lc, "chmod +x /home/dkzyt/.vnc/xstartup && chown -R dkzyt:dkzyt /home/dkzyt/.vnc"]
  - [bash, -lc, "systemctl enable docker"]
  - [bash, -lc, "curl -fsSL https://code-server.dev/install.sh | sh || true"]
  - [bash, -lc, "if [ -f /etc/apt/sources.list.d/vscode.list ]; then apt-get update && apt-get install -y code || true; fi"]
  - [bash, -lc, "echo 'Provisionamento DKZYT concluído. Configure uma senha VNC com: su - dkzyt -c \"vncpasswd\"' > /etc/motd"]
final_message: "DKZYT Virtual PC provisionado. Configure VNC e inicie a sessão XFCE."
USERDATA
echo
echo "[DKZYT] Arquivos preparados em $HOME/dkzyt-vm"
echo "Chave SSH privada: $HOME/dkzyt-vm/id_ed25519 (não compartilhe)."
echo "Agora execute: ./scripts/start-vm.sh"
echo "Observação: a imagem cloud precisa de firmware UEFI AArch64 fornecido pelo pacote QEMU."
