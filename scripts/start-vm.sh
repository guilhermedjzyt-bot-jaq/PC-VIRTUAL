#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
[ -f "$ROOT/vm.conf" ] && source "$ROOT/vm.conf"
: "${VM_RAM_MB:=2048}" "${VM_CPUS:=2}" "${VM_VNC_PORT:=5901}" "${VM_SSH_PORT:=2222}"
: "${VM_MAX_RAM_MB:=3072}" "${VM_DISK_NAME:=dkzyt-virtual-pc.qcow2}"
VM_DIR="$HOME/dkzyt-vm"
mkdir -p "$VM_DIR/logs"
if [ ! -f "$VM_DIR/$VM_DISK_NAME" ]; then
  echo "Disco não encontrado. Execute scripts/setup-vm.sh primeiro."
  exit 1
fi
if [ "$VM_RAM_MB" -gt "$VM_MAX_RAM_MB" ]; then
  echo "ERRO: VM_RAM_MB=$VM_RAM_MB excede o limite conservador VM_MAX_RAM_MB=$VM_MAX_RAM_MB."
  echo "Reduza a RAM em vm.conf. 64 GB não são adequados à maioria dos celulares."
  exit 1
fi
if [ "$VM_CPUS" -lt 1 ] || [ "$VM_CPUS" -gt 8 ]; then
  echo "ERRO: VM_CPUS deve estar entre 1 e 8."
  exit 1
fi
if pgrep -f "qemu-system-aarch64.*$VM_DISK_NAME" >/dev/null 2>&1; then
  echo "A VM parece já estar em execução."
  exit 0
fi
QEMU="$(command -v qemu-system-aarch64 || true)"
[ -n "$QEMU" ] || { echo "QEMU não encontrado. Rode setup-vm.sh."; exit 1; }
PREFIX="${PREFIX:-/data/data/com.termux/files/usr}"
FW=""
for candidate in \
 "$PREFIX/share/qemu/edk2-aarch64-code.fd" \
 "$PREFIX/share/qemu/edk2-aarch64-code.fd" \
 "$PREFIX/share/edk2-aarch64-code.fd"; do
  [ -f "$candidate" ] && FW="$candidate" && break
done
if [ -z "$FW" ]; then
  echo "Firmware UEFI AArch64 não encontrado no pacote instalado."
  echo "Verifique os arquivos em \$PREFIX/share/qemu e instale o pacote QEMU completo, se disponível."
  exit 1
fi
cd "$VM_DIR"
ARGS=(
 -name "DKZYT-VIRTUAL-PC"
 -machine virt
 -cpu max
 -smp "$VM_CPUS"
 -m "$VM_RAM_MB"
 -bios "$FW"
 -drive "if=none,file=$VM_DISK_NAME,format=qcow2,id=hd0"
 -device virtio-blk-device,drive=hd0
 -drive "file=fat:rw:$VM_DIR/seed,format=raw,if=none,id=cidata"
 -device virtio-blk-device,drive=cidata
 -netdev "user,id=net0,hostfwd=tcp:127.0.0.1:${VM_SSH_PORT}-:22,hostfwd=tcp:127.0.0.1:5901-:5901"
 -device virtio-net-device,netdev=net0
 -display none
 -vnc "127.0.0.1:0"
 -daemonize
 -pidfile "$VM_DIR/qemu.pid"
 -monitor "unix:$VM_DIR/qemu-monitor.sock,server,nowait"
)
echo "[DKZYT] Iniciando QEMU (TCG)..."
"$QEMU" "${ARGS[@]}" >> "$VM_DIR/logs/qemu.log" 2>&1
echo "VM iniciada. SSH encaminhado em 127.0.0.1:$VM_SSH_PORT."
echo "Console gráfico QEMU disponível em 127.0.0.1:5900."
echo "Após o primeiro boot, conecte por SSH: ssh -p $VM_SSH_PORT -i $HOME/dkzyt-vm/id_ed25519 dkzyt@127.0.0.1"
echo "Configure o VNC no convidado e conecte o cliente Android a 127.0.0.1:5901."
