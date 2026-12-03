# Pi bridge (Raspberry Pi 3 Model A+)

Lets the SortnScan app drive the sorter through a Raspberry Pi instead of an ESP32.

- **Controller:** MAULT's own Pi controller (`scripts/pi/controller` in
  [PurpleNinjaRadish/mault](https://github.com/PurpleNinjaRadish/mault/tree/sortscan-pi-bridge)) drives the
  PCA9685 servos and IR sensors and listens on a local socket. The installer downloads it.
- **Bridge (`bridge.py`):** advertises the Bluetooth service the ESP32 firmware uses (Nordic UART Service) and
  relays the same JSON commands between the phone and that socket. It shows up as `SortScan Pi XXXXXX`.

Because the bridge speaks the ESP32's Bluetooth protocol, MAULT's web app (mault.xyz in Chrome) should also
be able to connect to it for servo calibration.

## Install

1. Flash **Raspberry Pi OS Lite (64-bit)** with Raspberry Pi Imager. In its settings, set Wi-Fi, a user name and SSH.
2. SSH in, then:

   ```bash
   sudo apt-get install -y git
   git clone https://github.com/PurpleNinjaRadish/SortnScan.git
   cd SortnScan
   sudo bash pi-bridge/install.sh
   sudo reboot
   ```

3. Check: `systemctl status sortscan-controller sortscan-bridge`

Wiring is in [`docs/wiring.md`](../docs/wiring.md).

## Test

`cd pi-bridge && python3 -m unittest test_bridge`
