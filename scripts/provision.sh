#!/usr/bin/env bash
# Script opcional para executar DENTRO do Debian convidado como root.
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y xfce4 xfce4-goodies dbus-x11 firefox-esr git python3 python3-pip python3-venv nodejs npm docker.io curl wget nmap htop unzip zip build-essential thunar xfce4-terminal tigervnc-standalone-server
systemctl enable docker
echo "Pacotes principais instalados. Configure VNC com: su - dkzyt -c 'vncpasswd'"
