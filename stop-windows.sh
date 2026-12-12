#!/usr/bin/env bash
set -Eeuo pipefail
cd "$(dirname "$0")"
STORE="$PWD/vm-storage"

for name in websockify qemu; do
  file="$STORE/$name.pid"
  if [[ -f "$file" ]]; then
    pid="$(cat "$file")"
    if kill -0 "$pid" 2>/dev/null; then
      kill "$pid" || true
    fi
    rm -f "$file"
  fi
done

# Stop the software TPM daemon associated with this workspace.
pkill -f 'swtpm socket.*vm-storage/tpm' 2>/dev/null || true
echo "CarsonVM stopped. The Windows disk and TPM state were preserved."
