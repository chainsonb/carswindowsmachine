#!/usr/bin/env bash
set -Eeuo pipefail
cd "$(dirname "$0")"

MODE="${1:-normal}"
ROOT="$PWD"
ISO="$ROOT/isos/Win11.iso"
STORE="$ROOT/vm-storage"
DISK="$STORE/windows11.qcow2"
VARS="$STORE/OVMF_VARS.fd"
TPM="$STORE/tpm"
QEMU_LOG="$STORE/qemu.log"
QEMU_PID="$STORE/qemu.pid"
WEBSOCKIFY_LOG="$STORE/websockify.log"
WEBSOCKIFY_PID="$STORE/websockify.pid"
VNC_PORT=5901
WEB_PORT=6080

mkdir -p "$STORE" "$TPM"

if pgrep -f '[q]emu-system-x86_64.*windows11.qcow2' >/dev/null; then
  echo "CarsonVM appears to be running already."
  echo "Open the forwarded port 6080 in the Codespaces Ports tab."
  exit 0
fi

OVMF_CODE=""
OVMF_VARS_TEMPLATE=""
for candidate in /usr/share/OVMF/OVMF_CODE_4M.fd /usr/share/OVMF/OVMF_CODE.fd; do
  if [[ -f "$candidate" ]]; then OVMF_CODE="$candidate"; break; fi
done
for candidate in /usr/share/OVMF/OVMF_VARS_4M.fd /usr/share/OVMF/OVMF_VARS.fd; do
  if [[ -f "$candidate" ]]; then OVMF_VARS_TEMPLATE="$candidate"; break; fi
done

if [[ -z "$OVMF_CODE" || -z "$OVMF_VARS_TEMPLATE" ]]; then
  echo "Could not locate OVMF firmware files. Check that the 'ovmf' package installed."
  exit 1
fi

if [[ "$MODE" == "--install" ]]; then
  if [[ ! -f "$ISO" ]]; then
    echo "Missing Windows installation ISO: $ISO"
    echo "Download an official Windows 11 ISO from Microsoft and place it at isos/Win11.iso."
    exit 1
  fi
  if [[ ! -f "$DISK" ]]; then
    qemu-img create -f qcow2 "$DISK" 80G
  fi
  if [[ ! -f "$VARS" ]]; then
    cp "$OVMF_VARS_TEMPLATE" "$VARS"
  fi
  CD_ARGS=(-drive "file=$ISO,media=cdrom,if=ide,readonly=on")
else
  if [[ ! -f "$DISK" ]]; then
    echo "Windows disk not found. First run: ./start-windows.sh --install"
    exit 1
  fi
  if [[ ! -f "$VARS" ]]; then
    cp "$OVMF_VARS_TEMPLATE" "$VARS"
  fi
  CD_ARGS=()
fi

if [[ ! -S "$TPM/swtpm.sock" ]]; then
  rm -f "$TPM/swtpm.sock"
  swtpm socket --tpmstate "dir=$TPM" --ctrl "type=unixio,path=$TPM/swtpm.sock" \
    --tpm2 --log "file=$TPM/swtpm.log" --daemon
fi

# Wait briefly for the software TPM socket.
for _ in {1..30}; do
  [[ -S "$TPM/swtpm.sock" ]] && break
  sleep 0.2
done
if [[ ! -S "$TPM/swtpm.sock" ]]; then
  echo "Software TPM did not start. See $TPM/swtpm.log"
  exit 1
fi

# QEMU TCG is software emulation: no /dev/kvm or nested virtualization is required.
# It is intentionally configured conservatively for Codespaces; Windows will be slow.
qemu-system-x86_64 \
  -name CarsonVM-Windows \
  -machine q35,accel=tcg \
  -cpu max \
  -smp 2,sockets=1,cores=2,threads=1 \
  -m 6G \
  -drive "if=pflash,format=raw,readonly=on,file=$OVMF_CODE" \
  -drive "if=pflash,format=raw,file=$VARS" \
  -drive "file=$DISK,format=qcow2,if=ide" \
  "${CD_ARGS[@]}" \
  -chardev socket,id=chrtpm,path="$TPM/swtpm.sock" \
  -tpmdev emulator,id=tpm0,chardev=chrtpm \
  -device tpm-tis,tpmdev=tpm0 \
  -netdev user,id=net0 \
  -device e1000,netdev=net0 \
  -vga std \
  -display none \
  -vnc "127.0.0.1:$((VNC_PORT-5900))" \
  -monitor none \
  -no-reboot \
  >"$QEMU_LOG" 2>&1 &
echo $! > "$QEMU_PID"

# Start the browser VNC gateway.
sleep 2
if ! kill -0 "$(cat "$QEMU_PID")" 2>/dev/null; then
  echo "QEMU exited during startup. Recent log:"
  tail -60 "$QEMU_LOG" || true
  exit 1
fi

websockify --web=/usr/share/novnc "$WEB_PORT" "127.0.0.1:$VNC_PORT" \
  >"$WEBSOCKIFY_LOG" 2>&1 &
echo $! > "$WEBSOCKIFY_PID"

echo
echo "CarsonVM is starting."
echo "In Codespaces, open the PORTS tab and visit port $WEB_PORT."
echo "If it is not listed, forward port $WEB_PORT manually."
echo "QEMU log: $QEMU_LOG"
echo "Browser gateway log: $WEBSOCKIFY_LOG"
if [[ "$MODE" == "--install" ]]; then
  echo "Windows Setup should appear in the browser. Installation can take a long time under software emulation."
else
  echo "Booting the existing Windows disk."
fi
