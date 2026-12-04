# SortnScan

An Android app that scans Magic: The Gathering cards with the phone camera, recognizes them fully
offline, exports your list to collection sites, and drives a MAULT-style card sorter over Bluetooth.

## Download

Every push to `main` builds an APK with GitHub Actions and publishes it under
[Releases](../../releases). Open the newest release on your phone, download the `.apk` and install it.
All builds share one signing key (`app/sortscan-debug.keystore`, a throwaway key for personal
builds), so new versions install over old ones and keep your scanned list.

## What it does

- **Scan:** point the camera at a card. Recognition runs on the phone with CollectorVision's
  Cornelius (corner finder) and Milo (card matcher) models against a 115,000-image Scryfall catalog,
  downloaded once (about 36 MB). Upside-down cards are handled; unsure matches let you tap the right printing.
- **Cards:** edit quantity, finish, condition and language. Set names, numbers, prices and TCGplayer IDs
  are filled in from Scryfall when online.
- **Export:** Moxfield, ManaBox, Archidekt, Deckbox, MythicHub / Mythic Tools, EchoMTG, a generic
  Scryfall ID CSV, and a pasteable text list. None of these sites offers a public API for apps to add
  cards, so SortnScan writes each one's own import file.
- **Sort:** connects to the sorter over Bluetooth and routes each card by preset.

## Sort presets (3 modules = 6 side bins + the bottom bin)

| Preset | Groups (in bin order) | Bottom bin |
| --- | --- | --- |
| Color | White, Blue, Black, Red, Green, Multicolor | Colorless, lands, unsure |
| Mana value | 0 and X spells, 1, 2, 3, 4, 5+, 2+ pips of one color | Lands, unsure (and the pips group with only 3 modules) |
| Multicolor | BG + WB, UR + RW, WU + GU, UB + BR, RG + GW, three or more colors | Mono-colored, colorless, unsure |
| Rarity | Mythic, Rare, Uncommon, Common | Special rarities, unsure |
| Price | $20+, $5 to $20, $1 to $5, 25¢ to $1, under 25¢ | No price, unsure |
| Card type | Creatures, Instants and sorceries, Artifacts, Enchantments, Planeswalkers and battles, Lands | Other, unsure |

Color, mana value, multicolor and type sorts use Scryfall's Oracle Cards data (about 30 MB, downloaded
once from the Sort tab). Price sorting looks prices up live.

## Sorter hardware

The app speaks MAULT's sorter protocol over the Nordic UART Bluetooth service, so it works with the
MAULT ESP32 firmware or with a Raspberry Pi 3 Model A+ running the Pi bridge in [`pi-bridge/`](pi-bridge).

## In this repo

| Folder | What's there |
| --- | --- |
| `app/` | The Android app (Kotlin, Jetpack Compose) |
| `models/` | CollectorVision's Cornelius and Milo ONNX models |
| `pi-bridge/` | Bluetooth bridge, installer and nightly auto-updater for the Raspberry Pi 3 A+ |
| `hardware/phone-cradle/` | Phone cradle: OpenSCAD source and print-ready STLs |
| `docs/build-guide.md` | How the pieces fit and the build steps |
| `docs/parts-list.md` | Parts, what's bought, what's still needed |
| `docs/wiring.md` | Pi pins, servo channels, power supplies |
| `docs/exports.md` | Export formats and how to import on each site |

## Build locally

JDK 17 and the Android SDK, then `gradle assembleRelease`. The models in `models/` are copied into
the app's assets at build time.

## License and credits

AGPL-3.0, the same license as CollectorVision, whose models (`models/`) and image pipeline this app
uses. See `NOTICE.md`.
