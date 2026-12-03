#!/usr/bin/env bash
set -euo pipefail

if [[ $EUID -ne 0 ]]; then
  echo "Run with sudo: sudo bash pi-bridge/install.sh" >&2
  exit 1
fi

BRIDGE_DIR="$(cd "$(dirname "$0")" && pwd)"
CONTROLLER_REPO=https://github.com/PurpleNinjaRadish/mault.git
CONTROLLER_BRANCH=sortscan-pi-bridge
CONTROLLER_DIR=/opt/sortnscan/mault
STATE=/var/lib/sortscan

echo "Installing packages..."
apt-get update
DEBIAN_FRONTEND=noninteractive apt-get install -y git python3 python3-pip python3-smbus python3-lgpio python3-libgpiod bluez i2c-tools
pip3 install --break-system-packages bless

echo "Getting MAULT's sorter controller..."
if [[ -d "$CONTROLLER_DIR/.git" ]]; then
  git -C "$CONTROLLER_DIR" fetch --depth 1 origin "$CONTROLLER_BRANCH"
  git -C "$CONTROLLER_DIR" checkout -q FETCH_HEAD
else
  mkdir -p "$(dirname "$CONTROLLER_DIR")"
  git clone --depth 1 -b "$CONTROLLER_BRANCH" "$CONTROLLER_REPO" "$CONTROLLER_DIR"
fi

echo "Enabling I2C for the PCA9685 servo driver..."
raspi-config nonint do_i2c 0 || echo "Could not enable I2C automatically; enable it in sudo raspi-config."

mkdir -p "$STATE"
chmod 700 "$STATE"

cat > /etc/systemd/system/sortscan-controller.service <<UNIT
[Unit]
Description=SortnScan sorter controller (servos and IR sensors)
After=local-fs.target

[Service]
WorkingDirectory=$CONTROLLER_DIR
Environment=PYTHONPATH=$CONTROLLER_DIR
ExecStart=/usr/bin/python3 -m scripts.pi.controller.server --socket $STATE/controller.sock --config $STATE/calibration.json --board raspberry-pi --enable-motion
Restart=on-failure
RestartSec=3

[Install]
WantedBy=multi-user.target
UNIT

cat > /etc/systemd/system/sortscan-bridge.service <<UNIT
[Unit]
Description=SortnScan Bluetooth bridge for the phone app
After=bluetooth.service sortscan-controller.service
Wants=bluetooth.service sortscan-controller.service

[Service]
WorkingDirectory=$BRIDGE_DIR
ExecStartPre=/usr/bin/bluetoothctl power on
ExecStart=/usr/bin/python3 $BRIDGE_DIR/bridge.py --socket $STATE/controller.sock
Restart=on-failure
RestartSec=3

[Install]
WantedBy=multi-user.target
UNIT

systemctl daemon-reload
systemctl enable --now sortscan-controller.service sortscan-bridge.service

echo
echo "Done. Check status with:"
echo "  systemctl status sortscan-controller sortscan-bridge"
echo "  journalctl -u sortscan-bridge -f"
echo "If I2C was just enabled, reboot once: sudo reboot"
