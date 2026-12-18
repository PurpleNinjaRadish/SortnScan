#!/usr/bin/env bash
set -euo pipefail
STATE=/var/lib/sortscan
CONTROLLER_DIR=/opt/sortnscan/mault
chip="$(/usr/bin/python3 "$(dirname "$0")/gpio_chip.py")"
cd "$CONTROLLER_DIR"
export PYTHONPATH="$CONTROLLER_DIR"
exec /usr/bin/python3 -m scripts.pi.controller.server \
  --socket "$STATE/controller.sock" \
  --config "$STATE/calibration.json" \
  --board raspberry-pi \
  --gpio-chip "$chip" \
  --enable-motion
