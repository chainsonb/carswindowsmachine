#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

if ! command -v docker >/dev/null 2>&1; then
  echo "Docker is not installed. Install Docker Engine and Docker Compose first."
  exit 1
fi

if [ ! -f .env ]; then
  cp .env.example .env
  echo "Created .env from .env.example."
  echo "Edit .env and set WINDOWS_PASSWORD, then run ./start.sh again."
  exit 1
fi

if [ ! -e /dev/kvm ]; then
  echo "WARNING: /dev/kvm is missing. Hardware acceleration is unavailable."
  echo "Use a Linux host with virtualization enabled and KVM exposed."
fi

docker compose up -d
echo
echo "CarsonVM is starting."
echo "On the host, open: http://127.0.0.1:8006"
echo "Follow README.md for secure remote access."
