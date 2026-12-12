#!/usr/bin/env bash
cd "$(dirname "$0")"
echo "=== CarsonVM process status ==="
for name in qemu websockify; do
  file="$PWD/vm-storage/$name.pid"
  if [[ -f "$file" ]] && kill -0 "$(cat "$file")" 2>/dev/null; then
    echo "$name: running (PID $(cat "$file"))"
  else
    echo "$name: stopped"
  fi
done
echo
echo "=== Workspace disk ==="
du -sh vm-storage 2>/dev/null || true
echo
echo "=== Recent QEMU log ==="
tail -20 vm-storage/qemu.log 2>/dev/null || true
