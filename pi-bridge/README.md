# Pi bridge (Raspberry Pi 3 Model A+)

Lets the SortnScan app drive the sorter through a Raspberry Pi instead of an ESP32.

- **Controller:** MAULT's own Pi controller (`scripts/pi/controller` in
  [maultxyz/mault](https://github.com/maultxyz/mault/tree/master/scripts/pi/controller), currently pi-0.4.0) drives
  the PCA9685 servo drivers and IR sensors and listens on a local socket. It supports up to 10 modules: modules 6-10
  need a second PCA9685 at I2C address 0x41 and IR sensors on GPIO 5, 6, 13, 19 and 26. The installer downloads it.
- **Bridge (`bridge.py`):** advertises the Bluetooth service the ESP32 firmware uses (Nordic UART Service) and
  relays the same JSON commands between the phone and that socket. It shows up as `SortScan Pi XXXXXX`.

Because the bridge speaks the ESP32's Bluetooth protocol, MAULT's web app (mault.xyz in Chrome) should also
be able to connect to it for servo calibration.

## Install

1. Flash **Raspberry Pi OS Lite (64-bit)** with Raspberry Pi Imager. In its settings, set Wi-Fi, a user name and SSH.
2. SSH in, then:

   ```bash
   curl -fsSL https://raw.githubusercontent.com/PurpleNinjaRadish/SortnScan/main/pi-bridge/install.sh | sudo bash
   sudo reboot
   ```

   The installer keeps its copies in `/opt/sortnscan` (SortnScan and MAULT). If you installed before, run it once
   more: it moves you onto that layout and the auto-updater.

3. Check: `systemctl status sortscan-controller sortscan-bridge`

Wiring is in [`docs/wiring.md`](../docs/wiring.md).

## Automatic updates

A systemd timer runs `updater.py` every night around 3:30. It:

1. Skips the night if the phone sent the sorter commands in the last 15 minutes (the bridge touches
   `/var/lib/sortscan/activity` while you sort).
2. Fetches the newest SortnScan `main` and MAULT `master`.
3. Runs each one's unit tests on the new code, restarts both services and checks they stay up for 12 seconds.
4. If anything fails, puts both back on the versions that were running and restarts them.

Useful commands:

| Command | What it does |
|---|---|
| `sortscan-update --check` | Says whether an update is waiting, changes nothing |
| `sortscan-update --force` | Updates now, even if you sorted recently |
| `cat /var/lib/sortscan/update-status.json` | Result of the last run |
| `systemctl list-timers sortscan-update.timer` | When the next check runs |
| `sudo systemctl disable --now sortscan-update.timer` | Turns automatic updates off |

To stay on the PurpleNinjaRadish fork instead of upstream MAULT, install with
`SORTSCAN_CONTROLLER_REPO=https://github.com/PurpleNinjaRadish/mault.git SORTSCAN_CONTROLLER_BRANCH=sortscan-pi-bridge`.

## Test

`cd pi-bridge && python3 -m unittest test_bridge test_updater test_gpio_chip`
