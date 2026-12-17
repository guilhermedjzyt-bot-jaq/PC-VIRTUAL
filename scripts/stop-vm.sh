#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail
VM_DIR="$HOME/dkzyt-vm"
if [ ! -S "$VM_DIR/qemu-monitor.sock" ]; then
  echo "Monitor QEMU não encontrado; a VM pode já estar parada."
  exit 0
fi
printf 'system_powerdown\n' | nc -U "$VM_DIR/qemu-monitor.sock" || true
sleep 3
if [ -f "$VM_DIR/qemu.pid" ]; then
  PID="$(cat "$VM_DIR/qemu.pid")"
  kill "$PID" 2>/dev/null || true
  rm -f "$VM_DIR/qemu.pid"
fi
echo "Solicitação de desligamento enviada."
