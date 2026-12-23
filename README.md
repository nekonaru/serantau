<div align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/serantau-mark-dark.png" />
    <img src="assets/serantau-mark.png" alt="Serantau logo" width="200" />
  </picture>
  <h1>Serantau: Kurir Nusantara</h1>
  <p><b>Deliver packages across Indonesia in a three-lane endless runner with stacking,<br/>
  delivery bonuses, and changing time and weather. Fully offline.</b></p>

  <a href="https://github.com/nekonaru/serantau/releases"><img src="https://img.shields.io/github/v/release/nekonaru/serantau?style=flat-square&color=blue" alt="Release" /></a>
  <a href="https://github.com/nekonaru/serantau/actions/workflows/ci.yml"><img src="https://github.com/nekonaru/serantau/actions/workflows/ci.yml/badge.svg" alt="CI" /></a>
  <img src="https://img.shields.io/badge/Godot-4.7.2-478CBF?style=flat-square&logo=godotengine&logoColor=white" alt="Godot" />
  <img src="https://img.shields.io/badge/Platform-Android-3DDC84?style=flat-square&logo=android&logoColor=white" alt="Platform" />
  <img src="https://img.shields.io/badge/License-MIT-green?style=flat-square" alt="License" />
  <img src="https://img.shields.io/badge/Status-Active-brightgreen?style=flat-square" alt="Status" />
</div>

<br />

**English** | [Bahasa Indonesia](README.id.md)

> [!NOTE]
> Serantau is distributed as a sideloaded APK, so Android asks you to allow installs from unknown sources. The game itself is fully offline: no account, no server, no ads, and no in-app purchase.

---

## Table of Contents

- [About](#about)
- [Screenshots](#screenshots)
- [Features](#features)
- [Requirements](#requirements)
- [Installation](#installation)
- [Usage](#usage)
- [Project Structure](#project-structure)
- [Development](#development)
- [Testing](#testing)
- [Security](#security)
- [Continuous Integration](#continuous-integration)
- [FAQ](#faq)
- [Author](#author)
- [Disclaimer](#disclaimer)
- [License](#license)

---

## About

**Serantau** is a portrait endless runner about a courier whose motorcycle broke down on the first day of work. You run three lanes, stack packages on your back, dodge carts, crates, and roadblocks, and throw your load to the house at the side of the road. Bigger stacks pay more, but they also slow you down. Runs cross Bukittinggi, Jakarta, Surabaya, Yogyakarta, Bandung, Semarang, Palembang, Makassar, Bali, Lombok, Medan, Solo, and Pontianak under a changing sky, from morning haze to stormy nights, with your earnings kept in a local wallet for cosmetics and regional food collections.

> _"Tiga jalur. Tumpuk paket. Antar sampai tujuan."_

---

## Screenshots

<img src="assets/screenshots/menu.png" alt="Main menu" width="240" /> <img src="assets/screenshots/gameplay.png" alt="Gameplay" width="240" /> <img src="assets/screenshots/shop.png" alt="Shop" width="240" />

Main menu, gameplay with a delivery house on the left, and the cosmetic shop.

---

## Features

### Running

| Feature | Description |
|---------|-------------|
| **Three-lane runner** | Swipe or use keys to change lane, jump over low obstacles, and slide under high ones |
| **Opening chase** | A depot guard and dog chase you for the first 120 m, then return every 1500 m. Crashing during a chase means caught unless a shield or board saves you |
| **Courier board** | A board carried every run breaks on one crash instead of ending the run, or deploy it early with the Papan button, a double tap, Q, or gamepad Y for 4 seconds of protection. Collect 25 packages to recharge it |
| **Checked obstacle patterns** | Every pattern leaves a valid path and spaces rows by current speed, so runs stay fair at 18 m/s. Past 3000 m a harder solvable pool takes over |
| **Speed ramp** | Speed climbs from 8 m/s to 18 m/s every 200 m, with instant restart after a crash |
| **Speed feel** | Speed lines, a near miss camera kick, stumble animation after a save, streak pitched pickups, music that rises with speed, and a km/h readout |

### Deliveries

| Feature | Description |
|---------|-------------|
| **Package stacks** | Carry up to 10 packages. Stacks of 4+ pay x1.5 and stacks of 7+ pay x2, but heavy stacks change lanes slower |
| **Shaped package routes** | Straight, zigzag, diagonal, and jump arc groups guide lane changes and jumps |
| **House deliveries** | Houses appear with an arrow and a highlighted lane. Reach the outer lane, then swipe outward to throw your load. Special orders ask for 4 to 7 packages and pay a bonus |
| **Forgiving misses** | Miss a house and your packages stay on your back for the next one, while delivered rupiah stays in your wallet |

### Power-ups

| Feature | Description |
|---------|-------------|
| **Ojek Tumpangan** | Ride through obstacles, invincible for 6 seconds |
| **Jas Hujan** | A raincoat shield that blocks one crash |
| **Magnet Paket** | Pulls packages from all three lanes for 8 seconds |
| **Drone Kurir** | Fly over everything for 4 seconds, collecting a line of airborne packages |
| **Sepatu Lari** | Jump higher and longer for 6 seconds |
| **Paket Misteri** | A surprise reward: rupiah, a key, or a random power-up |

### Areas, Time, and Weather

| Feature | Description |
|---------|-------------|
| **Thirteen areas** | Bukittinggi with Jam Gadang, Jakarta with Monas, Surabaya with the Suramadu bridge, Yogyakarta with the Tugu monument, Bandung with Gedung Sate, Semarang with Lawang Sewu, Palembang with the Ampera bridge, Makassar with Benteng Rotterdam, Bali with a split temple gate, Lombok with Mount Rinjani, Medan with Istana Maimun, Solo with the Keraton, and Pontianak with the equatorial monument, swapping every 500 m through a named welcome gate |
| **Rideable containers** | Roll up a container ramp or jump onto its roof, run along the top collecting packages, then drop off the far end |
| **Moving trucks** | Oncoming container trucks drive toward you with a horn warning. Change lane or pass beside one for a near miss |
| **Coupled freight cars** | Two roofable freight cars in one lane with a small gap, so you can keep running from roof to roof |
| **Day cycle** | Morning, noon, evening, and night rotate every 400 m. Evenings pay x1.25, nights shorten view distance |
| **Weather cycle** | Clear, rain, and storm arrive with a 3 second warning and pay x1, x1.5, and x2. Wind never pushes you into a crash |

### Progress

| Feature | Description |
|---------|-------------|
| **Courier shop** | Spend earned rupiah on cosmetic uniforms, bags, caps, and board skins, browsable with Semua, Kurir, Papan, Gaya, and Upgrade filters |
| **Courier roster** | Unlock Rio, Nadia, Bima, and Sari with different hair, headwear, skin, and accents. Every courier plays the same |
| **Permanent upgrades** | Raise Magnet, Drone Kurir, Sepatu Lari, Ojek Tumpangan, and board recharge to level 5 |
| **Score multiplier** | Each completed mission raises your permanent score multiplier by 0.1, up to x5 |
| **Food collection** | Each area hides a special package, and its card records your best distance there. Collect it once to unlock keripik sanjai, kerak telor, rawon, gudeg, batagor, lumpia, pempek, coto makassar, sate lilit, ayam taliwang, bika ambon, timlo solo, or choi pan forever |
| **Courier missions** | Three rotating missions pay rupiah and keys, and one can be rerolled per day. Keys revive you once per run from the game over screen |
| **Nusantara Tour** | A weekly seeded challenge rotating through every area from the missions screen, with your best weekly score saved on this device and a key for each new record |
| **Local saves** | Wallet, keys, records, cosmetics, collection, missions, and settings save on your device with an automatic backup of the previous save. No account and no internet |
| **Lencana** | Eight lifetime badges from your saved totals, from first run to every regional food and every area |

---

## Requirements

| Dependency | Minimum Version | Notes |
|------------|-----------------|-------|
| **Godot** | 4.7.2 | Required only to build or test from source |
| **JDK** | 17 | Required only to export Android from source |
| **Android SDK** | Build-tools 35.0.1, Platform 35 | Required only to export Android from source |
| **Android device** | Android 7.0 (API 24) | Required to run the APK |
| **Windows** | 10 (64-bit) | Required only to run the desktop build |

> [!TIP]
> If you only want to play, you do not need Godot, the JDK, or the Android SDK. Download the APK from the [Releases](https://github.com/nekonaru/serantau/releases) page instead.

### Never used a terminal? Start here

<details>
<summary><b>How to open a terminal on Windows</b></summary>

1. Press the **Windows** key, type `PowerShell`, then press **Enter**
2. A blue window opens. That is where you type commands
3. Every `godot ...` or `git ...` command in this guide is typed in that window, followed by **Enter**

</details>

---

## Installation

### Option A: Download the APK (easiest)

1. Open the [Releases](https://github.com/nekonaru/serantau/releases) page
2. Download `serantau-android-arm64-v8a.apk` for most modern phones, `serantau-android-armeabi-v7a.apk` for older 32-bit phones, or `serantau-windows.exe` for Windows
3. On Android, open the file and allow installs from unknown sources when asked
4. Tap **MAIN** and read the short how-to-play panel on your first run

> [!IMPORTANT]
> Serantau requests no internet, account, camera, or storage permission. Vibration is used only for optional haptic feedback and can be turned off in Settings.

### Option B: Build from source (for development / to read or change the code)

#### 1. Get the project code

<details>
<summary><b>I have Git installed</b></summary>

```bash
git clone https://github.com/nekonaru/serantau.git
cd serantau
```

</details>

<details>
<summary><b>I don't have Git</b></summary>

1. Open the repository page on GitHub
2. Click the green **`Code`** button, choose **`Download ZIP`**
3. Extract the ZIP to a folder of your choice
4. In the terminal, go into the extracted folder, for example:

```bash
cd Downloads/serantau-main
```

</details>

#### 2. Install dependencies and verify

Install Godot 4.7.2 with its export templates, JDK 17, and the Android SDK components from the Requirements table. Set the Java and Android SDK paths in Godot under Editor Settings, Export, Android.

```bash
godot --headless --path . --import
godot --headless --path . --script res://tests/test_runner.gd
```

> [!IMPORTANT]
> The test run must end with `0 failed` before you continue.

#### 3. Build the APK

```bash
godot --headless --path . --export-release "Windows Desktop" "build/windows/serantau-windows.exe"
godot --headless --path . --export-release "Android" "build/android/serantau-android-arm64-v8a.apk"
godot --headless --path . --export-release "Android ARMv7" "build/android/serantau-android-armeabi-v7a.apk"
```

The Windows result is at `build/windows/serantau-windows.exe`. The Android results are at `build/android/serantau-android-arm64-v8a.apk` (most phones) and `build/android/serantau-android-armeabi-v7a.apk` (older 32-bit phones). A signed release build reads its keystore from the export credentials file, which is never committed.

---

## Usage

### First launch

1. Tap **MAIN** and read the how-to-play panel
2. Swipe left or right to change lane, up to jump, and down to slide
3. Collect packages, then deliver them when a house arrow appears
4. Tap **Jeda** at the top right, or press Esc, to pause

> [!NOTE]
> On desktop, use the arrow keys or WASD, Space to jump, and Esc or P to pause, or a gamepad with D-pad or stick, A to jump, B to slide, and Start to pause. Arrow keys and D-pad move focus between buttons in menus and panels. The run pauses by itself when the app loses focus.

### Everyday use

- Stack packages to 4 or 7 for bigger delivery bonuses, then aim for the highlighted outer lane
- Spend delivered rupiah on uniforms, bags, and caps in the shop
- Hunt the special package in each area to complete the food collection
- Complete courier missions for rupiah and keys; spend a key to revive once per run after a crash
- In Settings, toggle music, sound effects, vibration, lightning flashes, motion, and thick outlines, and set music and effects volume separately

---

## Project Structure

```
serantau/
├── autoload/
│   ├── save_data.gd              # local JSON save, wallet, settings
│   └── sound_bank.gd             # generated music and effects, plus licensed samples
├── scripts/
│   ├── config.gd                 # speeds, multipliers, maps, shop items
│   ├── main.gd                   # screens, HUD, shop, settings
│   ├── world.gd                  # pseudo-3D runner world and drawing
│   └── make_release_notes.py     # builds release notes from changelogs
├── scenes/
│   └── main.tscn                 # main scene (world plus UI layer)
├── assets/
│   ├── branding/                 # Serantau logo masters and renders
│   ├── icon/                     # app icon used by the Android export
│   ├── audio/                    # Kenney CC0 sound samples (see CREDITS.txt)
│   ├── fonts/                    # Baloo 2 fonts under the SIL OFL
│   └── screenshots/              # README screenshots
├── docs/
│   └── game-design.md            # locked design rules and numbers
├── tests/
│   └── test_runner.gd            # headless GDScript tests
├── .github/
│   └── workflows/                # CI checks and tagged releases
├── export_presets.cfg            # Windows and Android export presets
├── project.godot                 # Godot project settings
├── LICENSE                       # MIT License
├── README.md                     # main documentation (English)
└── README.id.md                  # documentation (Bahasa Indonesia)
```

---

## Development

### Adding a new area

1. Add the area entry to `MAPS` in `scripts/config.gd`, including its special package
2. Add the landmark silhouette for the new area id in `scripts/world.gd`
3. Keep the same three obstacle types and checked patterns. Add no new gameplay rule in the same change
4. Run the tests and a smoke run from the Testing section

### Adding a shop cosmetic

1. Add the item to `SHOP_ITEMS` in `scripts/config.gd` with a free default or a rupiah price
2. Apply its colors through the equipped item lookup in `scripts/main.gd`
3. Confirm the item can be bought, equipped, and kept after the app restarts

> [!WARNING]
> Files under `.godot/imported/` are generated by the import step. Do not edit them by hand. Change the source asset and run the import command instead.

---

## Testing

Verification before every push, all must be clean:

```bash
godot --headless --path . --import
godot --headless --path . --script res://tests/test_runner.gd
godot --headless --path . --fixed-fps 60 --quit-after 600 res://scenes/main.tscn
```

| Check | Requirement |
|-------|-------------|
| `--import` | Exits 0 with no script errors |
| `test_runner.gd` | Ends with `0 failed` |
| Main scene smoke run | Log contains no `SCRIPT ERROR` or `ERROR:` line |

There is no separate linter package. Script compilation is checked by the import step, the tests, and the smoke run in CI.

---

## Security

Serantau is an offline game. The Android export preset disables the internet permission, there are no accounts, ads, analytics, or servers, and save data stays in a local JSON file under `user://` that is validated on load. Signing keys live outside the repository and in CI secrets, and CI scans tracked files for secret material before building.

> [!NOTE]
> Found a vulnerability? Please report it privately using the route in [`SECURITY.md`](SECURITY.md) instead of opening a public issue.

---

## Continuous Integration

| Workflow | Purpose |
|----------|---------|
| `ci.yml` | Import, tests, smoke run, and packed-build check on pushes and pull requests |
| `release.yml` | On a `v*` tag, build the signed Android APK and Windows exe and publish the GitHub Release |

Release imports its keystore from repository secrets. The keystore file and its passwords are never committed.

---

## FAQ

<details>
<summary><b>Why is there no Play Store link?</b></summary>

Serantau is shared as a direct APK so the project stays free to publish. Android asks once for permission to install from unknown sources, and later APKs with the same signing key update in place.

</details>

<details>
<summary><b>Does Serantau need internet or an account?</b></summary>

No. Every run, shop purchase, and setting works offline, and all progress is stored only on your device.

</details>

<details>
<summary><b>How do I deliver packages without missing?</b></summary>

Watch for the house arrow. Move to the outermost lane on the house side early, wait until the delivery label says GESER, then swipe outward. A miss keeps your packages for the next house.

</details>

---

## Author

<div align="center">

| [![Nicolas Dwi Dharma](https://github.com/nekonaru.png?size=100)](https://github.com/nekonaru) |
|:---:|
| **Nicolas Dwi Dharma** |
| [github.com/nekonaru](https://github.com/nekonaru) |

</div>

---

## Disclaimer

Serantau is an independent project and is not affiliated with or endorsed by the cities, landmarks, or food producers shown in the game. Landmarks are simplified original drawings made for the game.

---

## License

Distributed under the **MIT License**. See [`LICENSE`](LICENSE) for more information.

Third-party assets keep their own licenses. The Baloo 2 typeface is under the SIL Open Font License (see [`assets/fonts/OFL.txt`](assets/fonts/OFL.txt)), and the sound samples in `assets/audio/` are CC0 works by Kenney (see [`assets/audio/CREDITS.txt`](assets/audio/CREDITS.txt)).
