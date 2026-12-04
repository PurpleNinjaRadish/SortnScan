# Build guide

## How it fits together

```
Phone (SortnScan app)                    Raspberry Pi 3 A+                  Sorter
camera -> corner finder -> card match    bridge.py  <->  MAULT controller   PCA9685 -> servos
sort rules pick a bin  --- Bluetooth --> (relays JSON)    (GPIO / I2C)      IR sensors
collection + CSV export
```

- **The phone is the brain.** Recognition runs offline with CollectorVision's models. The app picks the bin
  for each card and sends one route command.
- **The Pi only moves things.** It runs MAULT's controller (servos, sensors) and a small Bluetooth bridge.
- **No server.** Scryfall is used only for card details, prices and the one-time sorting data download.

## Steps

1. **Print the sorter** from MAULT's files (3 modules is the default build), plus the phone cradle in
   `hardware/phone-cradle`.
2. **Buy the parts** in [`parts-list.md`](parts-list.md).
3. **Wire it** as in [`wiring.md`](wiring.md). Keep the servo supply and the Pi supply separate.
4. **Set up the Pi** with [`pi-bridge/README.md`](../pi-bridge/README.md).
5. **Calibrate the servos.** The bridge advertises the same Bluetooth service as MAULT's ESP32, so MAULT's
   web app in Chrome should find it as `SortScan Pi XXXXXX`. (Not yet tried on real hardware.)
6. **Install the app** from [Releases](../../../releases) on your phone. On first run, download the card
   catalog (about 36 MB).
7. **Mount the phone** in the cradle so the camera sees the card sitting in module 1. Use the Scan tab to check
   it recognizes cards there.
8. **Test with about 10 cards:** Sort tab, Find sorter, pick a preset, Start. Then export the list and import
   it into Moxfield or ManaBox to check printings match.

## Things to check on first run

- If cards land on the opposite side from the bin map, the left/right flip in `SortRules.sideBin` needs
  swapping (MAULT notes the pusher commands are mirrored, and the app follows that).
- Mana value sorting needs **Update card data** on the Sort tab once (it stores mana costs).
- Price sorting needs internet.

## Sort presets

See the table in the main [README](../README.md#sort-presets-3-modules--6-side-bins--the-bottom-bin).
With 3 modules there are 6 side bins plus the bottom bin; groups past that share the bottom bin.

## Updates

- **App:** Settings > Updates. With "Update automatically" on, the app checks this repo's GitHub releases twice a
  day and offers each new APK; tap it to install (Android asks once to allow installs from SortnScan).
- **Card catalog:** new sets arrive as small daily catalog updates, applied automatically, so new cards are
  recognized without downloading the whole catalog again. Settings > "Check for new cards" does it now.
- **Sort data** (colors, mana values, types): refreshed weekly on Wi-Fi.
- **Pi:** nightly, tested, with automatic rollback. See [`pi-bridge/README.md`](../pi-bridge/README.md#automatic-updates).

