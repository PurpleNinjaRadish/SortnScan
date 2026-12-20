#!/usr/bin/env bash
set -euo pipefail

if [[ $EUID -ne 0 ]]; then
  echo "Run with sudo: sudo bash pi-bridge/install.sh" >&2
  exit 1
fi

ROOT=/opt/sortnscan
APP_REPO=https://github.com/PurpleNinjaRadish/SortnScan.git
APP_DIR=$ROOT/SortnScan
BRIDGE_DIR=$APP_DIR/pi-bridge
CONTROLLER_REPO=${SORTSCAN_CONTROLLER_REPO:-https://github.com/maultxyz/mault.git}
CONTROLLER_BRANCH=${SORTSCAN_CONTROLLER_BRANCH:-master}
CONTROLLER_DIR=$ROOT/mault
STATE=/var/lib/sortscan

write_units() {
  cat > /etc/systemd/system/sortscan-controller.service <<UNIT
[Unit]
Description=SortnScan sorter controller (servos and IR sensors)
After=local-fs.target

[Service]
ExecStart=/bin/bash $BRIDGE_DIR/run_controller.sh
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
ExecStartPre=-/usr/sbin/rfkill unblock bluetooth
ExecStartPre=/bin/sh -c 'for attempt in \$(seq 30); do /usr/bin/bluetoothctl power on | grep -q succeeded && exit 0; sleep 1; done; echo "Bluetooth adapter did not power on"; exit 1'
ExecStart=/usr/bin/python3 $BRIDGE_DIR/bridge.py --socket $STATE/controller.sock --activity-file $STATE/activity
Restart=on-failure
RestartSec=3

[Install]
WantedBy=multi-user.target
UNIT

  cat > /etc/systemd/system/sortscan-update.service <<UNIT
[Unit]
Description=Update the SortnScan bridge and MAULT sorter controller
After=network-online.target
Wants=network-online.target

[Service]
Type=oneshot
Environment=SORTSCAN_CONTROLLER_BRANCH=$CONTROLLER_BRANCH
ExecStart=/usr/bin/python3 $BRIDGE_DIR/updater.py --root $ROOT
UNIT

  cat > /etc/systemd/system/sortscan-update.timer <<UNIT
[Unit]
Description=Check for SortnScan Pi updates every night

[Timer]
OnCalendar=*-*-* 03:30
RandomizedDelaySec=45min
Persistent=true

[Install]
WantedBy=timers.target
UNIT

  cat > /usr/local/bin/sortscan-update <<'CMD'
#!/usr/bin/env bash
exec sudo /usr/bin/python3 /opt/sortnscan/SortnScan/pi-bridge/updater.py --root /opt/sortnscan "$@"
CMD
  chmod 755 /usr/local/bin/sortscan-update
  systemctl daemon-reload
}

if [[ "${1:-}" == "--units-only" ]]; then
  write_units
  exit 0
fi

echo "Installing packages..."
apt-get update
DEBIAN_FRONTEND=noninteractive apt-get install -y git python3 python3-pip python3-smbus python3-lgpio python3-libgpiod bluez i2c-tools
pip3 install --break-system-packages bless

mkdir -p "$ROOT"

echo "Getting SortnScan (bridge and updater)..."
if [[ ! -d "$APP_DIR/.git" ]]; then
  git clone --depth 1 --filter=blob:none --sparse -b main "$APP_REPO" "$APP_DIR"
  git -C "$APP_DIR" sparse-checkout set pi-bridge
else
  git -C "$APP_DIR" fetch --depth 1 origin main
  git -C "$APP_DIR" checkout -q --force FETCH_HEAD
fi

echo "Getting MAULT's sorter controller..."
if [[ ! -d "$CONTROLLER_DIR/.git" ]]; then
  git clone --depth 1 --filter=blob:none --sparse -b "$CONTROLLER_BRANCH" "$CONTROLLER_REPO" "$CONTROLLER_DIR"
else
  git -C "$CONTROLLER_DIR" remote set-url origin "$CONTROLLER_REPO"
fi
git -C "$CONTROLLER_DIR" sparse-checkout set scripts/pi/controller
git -C "$CONTROLLER_DIR" fetch --depth 1 origin "$CONTROLLER_BRANCH"
git -C "$CONTROLLER_DIR" checkout -q --force FETCH_HEAD

echo "Testing the controller..."
(cd "$CONTROLLER_DIR" && python3 -m unittest scripts.pi.controller.test_controller)

echo "Enabling I2C for the PCA9685 servo drivers..."
raspi-config nonint do_i2c 0 || echo "Could not enable I2C automatically; enable it in sudo raspi-config."

mkdir -p "$STATE"
chmod 700 "$STATE"

write_units
systemctl enable --now sortscan-controller.service sortscan-bridge.service sortscan-update.timer

echo
echo "Done. Check status with:"
echo "  systemctl status sortscan-controller sortscan-bridge"
echo "  journalctl -u sortscan-bridge -f"
echo "Updates install every night around 3:30. Update now with: sortscan-update --force"
echo "Last update result: cat $STATE/update-status.json"
echo "If I2C was just enabled, reboot once: sudo reboot"
