# Serantau: Kurir Nusantara

## Goal

Serantau is a portrait endless runner played offline on Android. The player is a courier whose motorcycle broke down on the first day of work. The player runs along three lanes, collects packages, avoids obstacles, and throws the carried packages to a house at the side of the road.

The game ships as a sideloaded Android APK built with Godot. Windows builds are for development and testing. There is no server, no account, no ads, and no in-app purchase.

## Locked decisions

- **Name:** Serantau: Kurir Nusantara
- **Engine:** Godot 4.7 with GDScript
- **Primary target:** Android 7.0 (API 24) and newer, portrait, touch controls
- **Secondary target:** Windows desktop with keyboard controls
- **Distribution:** signed APK shared directly, for example through a GitHub Release
- **Cost rule:** no paid engine license, store registration, server, analytics, or asset pack
- **UI language:** Bahasa Indonesia
- **Art rule:** original flat cartoon art only. No copied characters, logos, or assets from other runners.
- **Culture rule:** ceremonies and cultural events are respectful roadside decoration, never obstacles to hit and never targets for jokes.

## Presentation

The view is fake 3D from behind and slightly above the courier. Far objects are small near the vanishing point and grow as they approach. The player stays at a fixed screen position near the bottom. The road, lanes, houses, and roadside props move toward the player by distance in meters.

The visual direction uses the supplied Serantau identity: deep teal, warm gold, cream, and bright flat colors with strong outlines. Obstacles keep a bright outline at night and in rain, widened further by the optional thick outline setting. Shield and board saves trigger a brief stumble wobble, near misses add a small camera kick, speed lines appear at high speed or high streak, pickup pitch rises with streak, and music pitch rises in discrete steps with speed and streak. A caught courier is drawn with the guard and dog close beside them. House roofs, overhead banners, truck cabs, full barriers, lamp posts, shop roofs, and gantry beams blend toward the current area accent, and landmarks gain warm window and deck lights at night. Spawned patterns carry a row id so spacing checks measure row fronts when a fast truck shares a row with slower obstacles.

## Controls

| Action | Touch | Keyboard |
|--------|-------|----------|
| Move left | Swipe left | Left arrow or A |
| Move right | Swipe right | Right arrow or D |
| Jump | Swipe up | Up arrow, W, or Space |
| Slide | Swipe down | Down arrow or S |
| Pause | Pause button | Esc or P |
| Confirm in menu, pause, and game over | Tap the button | Enter, keypad Enter, or Space |
| Deploy board | Papan HUD button or a double tap within 300 ms | Q or gamepad Y |
| Start weekly tour from menu | Tur Nusantara menu button | T |
| Menu shortcuts | Tap the menu button | M missions, C collection, S settings, H how to play |
| Gamepad gameplay and menus | - | D-pad or left stick to move, A jump or confirm, B slide or back, Start pause or resume |
| UI focus | Tap a button | Arrow keys or D-pad move focus across menu and panel buttons and checkboxes, Enter, Space, or A activates the focused control |

Swipes use the dominant axis. One swipe performs one action. Jump input is buffered briefly so a slightly early swipe still counts.

## Core rules

- Start speed is 8 meters per second.
- Speed rises by 0.5 every 200 meters, up to 18 meters per second.
- A banner and chime mark every 1000 meters, combining with the welcome banner when a gate falls on the same distance.
- One crash ends the run unless a shield, the Courier board, or an invincibility effect is active, or the courier spends one key to revive once per run.
- Every run opens with a 120 meter chase by a depot guard and dog. A crash during the chase is a catch unless a shield or board saves the run. Escaping the chase distance ends the pursuit, and the chase returns for another 120 meters every 1500 meters after that.
- Every obstacle pattern must leave at least one valid solution.
- The first 40 meters of a run contain no obstacles.
- Pause is automatic when the app loses focus.
- Android Back pauses during a run, returns from submenus, and quits only from the main menu.
- The screen stays awake while playing or paused, and returns to the normal display timeout in the menu and on the game over screen.

## Obstacles

There are six logical obstacle types:

- **Low:** jump over it.
- **High:** slide under it.
- **Full:** change lane.
- **Container:** roll up its front ramp or jump onto its roof, run along the top, and drop off the far end. Entering its side at ground level crashes.
- **Truck:** an oncoming container truck. Change lane, jump over it at drone height, or pass through it while invincible. It honks once when it reaches 40 meters.
- **Freight:** two coupled container cars in one lane with a 3 meter gap between roofs.

Patterns are picked from checked templates in four tiers: under 250 meters, under 800, the standard late pool, and a harder pool past 3000 meters. The gap between patterns scales with current speed so the player always has reaction time. Random single obstacles are never spawned without a pattern check. Truck patterns wait until the closing gap to the previous row is safe, and pattern scheduling accounts for freight length.

## Packages and delivery

- Packages spawn in small groups: straight lines, zigzags across lanes, diagonals, and jump arcs whose raised middle packages require a jump.
- The courier carries at most 10 packages on the back.
- Carrying 7 to 10 packages makes lane changes 25 percent slower.
- A delivery house appears every 100 to 150 meters and only when the courier carries at least one package.
- About one house in four is a special order asking for 4 to 7 packages. It shows a gold badge, pays a 25 percent bonus when met, and rejects an early throw without losing packages.
- The first house appears early so the player learns the main mechanic.
- The house and its side are shown from about 70 meters away with a large arrow and a highlighted target lane.
- The courier must be in the outermost lane on the house side, then swipe outward inside the last 35 meters to throw all carried packages.
- If the courier misses, the packages stay on the back and the next house follows later.
- Full barriers never spawn in the target lane while a house is within 50 meters.

Delivery money is calculated at the moment of delivery:

`1000 x package count x stack multiplier x time multiplier x weather multiplier`

Stack multiplier is x1 for 1 to 3 packages, x1.5 for 4 to 6 packages, and x2 for 7 to 10 packages. A streak multiplier from consecutive pickups, near misses, and deliveries multiplies the result further, from x1 up to x2, decaying after 4 idle seconds. The result is rounded to the nearest 100 rupiah.

Score is run distance in meters plus earned money divided by 100. Delivered money stays in the wallet even if the run later ends. Undelivered packages are lost when the run ends.

## Power-ups

- **Ojek Tumpangan:** invincible for 6 seconds at level 1, plus 0.75 seconds per upgrade level.
- **Jas Hujan:** blocks one crash and remains active until used.
- **Magnet Paket:** pulls packages from all lanes for 8 seconds at level 1, plus 1 second per upgrade level.
- **Drone Kurir:** flies over every obstacle for 4 seconds at level 1, plus 0.5 seconds per upgrade level, gathering a spawned line of airborne packages. Ground pickups are skipped while high, unless the magnet is active.
- **Sepatu Lari:** jumps at 1.35 times the normal velocity for 6 seconds at level 1, plus 1 second per upgrade level.
- **Paket Misteri:** pays a random reward of rupiah, one key, or a random other power-up.
- **Courier board:** equipped for every run. One fatal crash breaks it and grants 2 seconds of invincibility instead of ending the run. It can also be deployed early with the HUD Papan button, the Q key, or gamepad Y for 4 seconds of protection, after which it is spent. Collecting 25 packages recharges it at board level 1, minus 3 packages per upgrade level to a minimum of 10. Board skins are cosmetic only.

## Maps

- **Bukittinggi:** Jam Gadang silhouette, green hills, keripik sanjai as the special package.
- **Jakarta:** Monas and city skyline, kerak telor as the special package.
- **Surabaya:** Suramadu bridge silhouette, rawon as the special package.
- **Yogyakarta:** Tugu monument silhouette, gudeg as the special package.
- **Bandung:** Gedung Sate silhouette, batagor as the special package.
- **Semarang:** Lawang Sewu silhouette with arched halls and twin towers, lumpia as the special package.
- **Palembang:** Ampera bridge silhouette with twin towers, cables, deck, and trusses, pempek as the special package.
- **Makassar:** Benteng Rotterdam star-fort silhouette with bastions and a central gate, coto makassar as the special package.
- **Bali:** split temple gate silhouette with two stepped towers, sate lilit as the special package. Cultural structures stay respectful roadside decoration with lantern lights at night.
- **Lombok:** Mount Rinjani cone silhouette with crater notch and slope lake, ayam taliwang as the special package.
- **Medan:** Istana Maimun silhouette with three domes, arched facade, and side towers, bika ambon as the special package.
- **Solo:** Keraton silhouette with a stepped central gate and layered palace roofs, timlo solo as the special package. Cultural structures stay respectful roadside decoration with lantern lights at night.
- **Pontianak:** Equatorial monument silhouette with a globe ring and finial, choi pan as the special package.

The map changes every 500 meters through a welcome gate whose banner names the destination area. The first 45 meters after a gate are obstacle free and show the area name. The maps differ only in backdrop, colors, obstacle skins, and special package. They share the same gameplay rules.

Further areas stay as later candidates only after their own small design and play test. A new area mechanic is added only after its own small design and play test, never as part of a bulk map batch. The weekly Nusantara Tour rotates through every area by week number modulo the area count, starts with a seed derived from the current week, locks that map for the run, and stores the best weekly score locally. Beating the stored best in the tour area grants one key, so the reward is at most once per week. Tour pattern choices and gaps use local generators seeded by pattern count, independent of prop, package, and power-up rolls. Visual effects draw from a separate random stream, and spawn thresholds accumulate, so a tour seed produces the same spawn sequence at any frame rate.

## Time and weather

Time advances morning, noon, evening, then night, changing every 400 meters. The music variant rotates by time plus area index, modulo four. Evening multiplies delivery money by 1.25. Night shortens view distance, but obstacle outlines and the courier lamp keep patterns readable.

Weather starts clear for the first 60 seconds, then changes with a 3 second warning:

- **Clear:** normal play, money x1.
- **Rain:** lane changes are slower, money x1.5.
- **Storm:** strong visual effects and money x2, but wind never pushes the courier into an obstacle.

Lightning flashes can be reduced in settings. While playing, rain and storm also run a generated rain ambience replayed through the finished signal, stronger in storms, following the sound effects setting and stopping on pause, menu, and game over.

## Screens and save data

Screens are the main menu, how to play, shop, collection, badges, missions, settings, about, pause with the current run summary, and game over. The about screen lists the version, author, MIT license note, engine, font, and audio credits, plus the stored run log count with a clipboard copy button.

Finished runs also append one JSON line to a local run log capped at the last 200 entries, holding distance, score, deliveries, streak, board breaks, catch and tour flags, average FPS, play seconds, version, and device. It stays on the device and is the input for tuning difficulty and performance. The HUD stacks the stats panel and pause row first, then the area label with gate distance and weather countdown, then the status chip row, then one slot for house guidance or banners with the house taking priority. The stats panel shows distance with current speed in km/h, running score, run money, carried packages and keys, while the status row shows active power-up state, streak multiplier with remaining seconds, and the permanent score multiplier above x1. The pause panel repeats the run summary with best streak, board breaks, a chase catch when they apply, and meters run in the current area. Near misses, board recharge, escapes, and horns add short haptics when vibration is enabled. Footsteps use a generated sound per area.

Local save data holds wallet money, keys, best score, best distance, best streak, lifetime totals (runs, deliveries, packages, distance, drone flights, active play seconds), daily claim state, completed mission count, weekly tour best scores by area and the legacy weekly marker, best distance per area, power-up upgrade levels, owned and equipped cosmetics and couriers, collected regional foods, three active missions with baselines, and settings for volumes, vibration, reduced flashes, reduced motion, and thick outlines. Save data uses a versioned JSON file under `user://` and is validated on load. The previous good save is kept as a .bak copy that load falls back to when the primary file is corrupt. Saves from older versions merge into the current defaults, while saves from a newer app version are rejected. A finished run is recorded when the app goes to the background on the game over screen. Three rotating missions pay rupiah and keys; a persisted mission cursor keeps the rotation moving past the first three ids, and each completion raises the permanent score multiplier by 0.1 up to x5. One mission can be rerolled per day from the missions screen, and a reroll keeps three unique active missions. Keys revive once per run. The first play session of each day grants a daily reward on a 7-day cycle: keys every day, plus bonus rupiah on days 3 and 7, and the popup reports both parts. It is claimed at launch, on returning to the menu, and on the game over screen, so a session left open across midnight is covered.

The shop sells cosmetics and permanent upgrades, paid with earned in-game money. Prices live in config and are tuned after measured runs. Shop categories are uniform, bag, cap, board skin, and courier, browsable through Semua, Kurir, Papan, Gaya, and Upgrade filters. Couriers differ only in appearance. Upgrades raise Magnet, Drone Kurir, Sepatu Lari, and Ojek Tumpangan durations, and reduce the board recharge count.

## Performance rules

- Pool obstacles, packages, houses, and props. Do not create nodes every frame. Cache sky colors by map, time, and half-meter distance bucket within a frame.
- Cap pixel ratio for rendering cost on mid-range phones.
- Avoid dynamic lights. Fake the courier lamp with a transparent polygon.
- Test on a real mid-range Android phone before release.

## Build stages

1. Godot portrait project and an empty signed APK that installs and opens.
2. Three lane runner with jump, slide, checked patterns, crash, and restart.
3. Packages, delivery houses, money, and a short first-run tutorial.
4. Bukittinggi and Jakarta with gate transitions.
5. Time and weather layers with readability checks.
6. Power-ups, local save, shop, collection, and settings.
7. Final art and audio pass, real-device performance pass, signed release APK.
8. Post-launch systems shipped through v2.52.0: rideable containers, drone flight, streaks, daily rewards, missions with keys, reroll and revive, tour record keys, the about screen, lifetime badges, the save backup and migration, the resume focus release, manual board deploy, the HUD pills, the delivery-based tutorial, the late-game pattern tier, and the local run log with average FPS, the opening and recurring chase, Courier board, moving trucks and coupled freight, shaped package routes, collectible couriers, permanent upgrades and score multiplier, Yogyakarta, Bandung, Semarang, Palembang, Makassar, Bali, Lombok, Medan, Solo, Pontianak, the weekly rotating Nusantara Tour with bests per area, the final speed-feel polish, the shop and HUD polish, deterministic tour seeding, mission bars, collection silhouettes, rain ambience, distance milestones, area tints, night landmark lights, tinted roadside props, area music variants, the cached area accent, best distance per area, the sky color cache, the pause run summary with details and current-area distance, the menu tour shortcut, the T tour shortcut, keyboard confirmation including pause resume, menu keyboard shortcuts, gamepad controls, focus navigation across menu and panels, HUD distances, total play time, speed readout, total distance, feedback haptics, thick outlines, the streak expiry cue, the HUD streak timer, the weather countdown, double tap board deploy, per-area tour records, the deterministic tour streams, the restacked HUD, and the depth-sorted gate.

## Zero cost release notes

Godot, the Android SDK, and the JDK are free. The release keystore is generated locally and backed up outside the repository. It is never committed. Updates keep the same package name and signing key so the new APK can replace the old one.
