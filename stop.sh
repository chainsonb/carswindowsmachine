#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
docker compose down
echo "CarsonVM stopped. The ./storage directory was preserved."
