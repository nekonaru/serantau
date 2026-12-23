# Changelog

## v2.54.0

Serantau v2.54.0 adds special delivery orders and the new game logo.

## New features

- **Special orders.** About one house in four now asks for a minimum of 4 to 7 packages, shown as a gold badge on the house and in the HUD guidance. Delivering the minimum pays a 25 percent bonus, and throwing early keeps your packages.
- **New logo.** The main menu now shows the full Serantau: Kurir Nusantara lockup with the winged package emblem, the sun, and the Kurir Nusantara ribbon. The SVG source ships in the branding folder.

## v2.52.2

Serantau v2.52.2 limits release write access to the publish job.

## Improvements

- **Least privilege release.** The build job now runs with read-only repository access and passes its artifacts to a separate publish job that alone may write a release.

## v2.52.1

Serantau v2.52.1 hardens the release pipeline and publishes checksums.

## Improvements

- **Checksummed downloads.** Every release now attaches a SHA256SUMS.txt so you can verify the APK and exe files.
- **Pinned CI actions.** Workflow actions are pinned to exact commit SHAs.
- **Keystore cleanup.** The decoded signing keystore is deleted at the end of the release job, even on failure.

## v2.52.0

Serantau v2.52.0 restacks the HUD and sorts the welcome gate with the world.

## Improvements

- **Uncluttered HUD.** The area label now sits below the stats panel, the status chip below that, and one slot shows either house guidance or a banner, with the house taking priority.
- **Gate in depth order.** The welcome gate is now drawn as a sorted world entry, so it no longer overlays obstacles or the courier in front of it.

## v2.51.0

Serantau v2.51.0 makes tours deterministic across frame rates and fixes weather timing and drone landings.

## Improvements

- **Deterministic tour runs.** Visual effects now use their own random stream, and spawn schedules accumulate from their thresholds, so the same tour seed spawns the identical sequence at 30, 60, and 120 fps.
- **Exact row spacing.** Spawned rows are placed on their threshold, so the minimum row distance no longer shrinks by a frame of overshoot.

## Bug fixes

- **First weather change was late.** Weather now starts counting at zero, so the first change is warned at about 60 seconds as designed.
- **Drone landing could crash.** Touching down from drone flight now grants a one second safe window without a speed boost.
- **Outdated security policy.** SECURITY.md now lists 2.x as the supported series.

## v2.50.1

Serantau v2.50.1 fixes twelve audit bugs across new installs, missions, input, saves, and the HUD.

## Bug fixes

- **New installs had no missions.** Loading with no save file now validates and creates the three active missions.
- **Mission rotation stalled.** A persisted mission cursor now advances the rotation instead of repeating the first three missions.
- **Gamepad unused in play.** Joypad buttons and the left stick now reach jump, slide, lanes, pause, and board deploy, with an axis latch so holding a stick presses once.
- **Fast swipes deployed the board.** Tap timing moved to release with a short-distance check, so a swipe never counts as a tap.
- **Saves and revives sped the courier up.** The 25 percent speed boost is now tied to Ojek, not to invincibility from a shield, board, or revive.
- **Android Back quit the game.** Back is now handled per screen and only quits from the main menu.
- **Daily streak broke after midnight.** Yesterday is now computed in local time instead of UTC.
- **Wrong save types aborted sanitizing.** Null, array, and string values are coerced before clamping.
- **Revive after backgrounding lost records.** Backgrounding on the game over screen records the run and hides revive.
- **Reset kept the backup and run log.** Hapus Semua Data now also removes the .bak copy and the run log.
- **Normal runs stuck after a tour.** The tour seed is dropped and the generator randomized when a tour ends.
- **Throw origin doubled the jump height.** Projectiles now start from the already-offset player position.

## v2.50.0

Serantau v2.50.0 shows how long the current weather lasts in the HUD.

## Improvements

- **Weather countdown.** The area label now shows the remaining seconds of the current rain or storm, so you know when it changes.

## v2.49.0

Serantau v2.49.0 lets you deploy the board with a double tap.

## New features

- **Double-tap board deploy.** On touch, tapping twice within 300 ms anywhere on the screen deploys the Courier board, the same as the Papan button, Q, or gamepad Y.

## v2.48.1

Serantau v2.48.1 claims the daily reward whenever a new day starts, not only at launch.

## Bug fixes

- **Daily reward across midnight.** The daily reward is now also claimed on returning to the menu and on the game over screen, so a session left open overnight receives the next day's reward without a restart.

## v2.48.0

Serantau v2.48.0 keeps the screen awake during runs and shows your running score.

## New features

- **Running score in the HUD.** The top-left panel now shows your live score beside distance, money, packages, and keys.

## Improvements

- **Screen stays on while playing.** The display no longer dims or locks during a run or its pause menu, and normal timeout returns on the menu and game over.

## v2.47.0

Serantau v2.47.0 completes focus navigation for the volume sliders and remaining back buttons.

## Improvements

- **Focusable volume sliders.** Both volume sliders now accept focus with a visible focus ring and adjust with the arrow keys, D-pad, or left stick.
- **Focusable back and reset buttons.** The shop, missions, and settings back buttons and Hapus Semua Data now accept keyboard and gamepad focus.

## v2.46.0

Serantau v2.46.0 enlarges the board tap target and trims per-frame work.

## Improvements

- **Bigger board button.** The Papan HUD button is now 64 px tall for a comfortable touch target.
- **Hoisted draw sort.** The draw order comparator is created once instead of every frame.
- **Project settings cleanup.** Removed a meaningless 3D physics engine override from a 2D game.

## v2.45.0

Serantau v2.45.0 records a local run log with average FPS for playtest tuning.

## New features

- **Local run log.** Each finished run appends one JSON line with distance, score, deliveries, streak, board breaks, a catch flag, tour flag, average FPS, play seconds, version, and device to a local log capped at the last 200 runs.
- **Average FPS per run.** Runs now average their frame rate, shown in the run log and stats.
- **Copy log from Tentang.** The about screen shows how many run entries are stored and copies the log to the clipboard.

## v2.44.0

Serantau v2.44.0 adds a harder obstacle tier past 3000 meters.

## New features

- **Late-game pattern tier.** Past 3000 meters the pattern pool switches to thirteen harder but still solvable mixes: trucks beside containers, paired containers, doubled freight, and full barriers beside rideable lanes.

## v2.43.0

Serantau v2.43.0 fixes run loss on background, migrates old saves, extends tutorial hints, and improves HUD readability.

## Improvements

- **Readable HUD text.** Status and house guidance now sit on a translucent dark pill instead of bare gold text over the sky.
- **Tutorial until first delivery.** Hints keep appearing until your first successful delivery, not only for two runs.
- **Save migration.** Saves from older versions now merge into the current defaults instead of being discarded. Saves from a newer app version are still rejected.

## Bug fixes

- **Run recorded on background.** Closing or backgrounding the app on the game over screen now records the run before it is lost.

## v2.42.0

Serantau v2.42.0 lets you deploy the Courier board yourself.

## New features

- **Manual board deploy.** A Papan button in the HUD, Q on desktop, and Y on a gamepad deploy the Courier board on demand for 4 seconds of protection, then the board is spent. Crash-save still works if you never deploy it, and packages recharge it as before.

## v2.41.1

Serantau v2.41.1 releases UI focus when a run resumes.

## Bug fixes

- **Focus on resume.** Resuming from pause or revive now releases the focused panel button, so Space and A stay jump instead of pressing a hidden menu button.

## v2.41.0

Serantau v2.41.0 protects your progress with an automatic save backup.

## Improvements

- **Save backup.** Every save now keeps the previous good file as a .bak copy, and loading falls back to it when the main save is truncated or corrupt, instead of silently resetting to defaults.

## v2.40.0

Serantau v2.40.0 adds a Lencana badge screen with long-term goals.

## New features

- **Lencana.** A badge screen from the collection tracks eight lifetime goals: first run, 25 houses, 250 packages, 25 km, streak 15, 10 missions, every regional food, and running in every area. Badges are computed from your saved totals with no new save fields.

## v2.39.0

Serantau v2.39.0 adds a Tentang Serantau screen with version, license, and asset credits.

## New features

- **Tentang Serantau.** Settings now opens an about panel listing the app version, the author, the MIT license note for code and content, and credits for Godot, the Baloo 2 font, and Kenney audio.

## v2.38.0

Serantau v2.38.0 pays a key for a new weekly tour record.

## New features

- **Tour record key.** Beating your best weekly tour score in the tour area now grants one key, with a popup on the game over screen. Only improvements pay, so the reward is once per week at most.

## v2.37.0

Serantau v2.37.0 lets you swap one mission per day.

## New features

- **Mission reroll.** Each mission card now has a Ganti misi button that swaps it for the next unused mission, once per day, keeping three active missions without duplicates.

## v2.36.0

Serantau v2.36.0 brings the depot chase back every 1500 meters.

## New features

- **Recurring chase.** After the opening chase, the guard and dog return for another 120 meters every 1500 meters, with a warning banner. Crashing during any chase still means caught unless a shield or board saves the run.

## v2.35.0

Serantau v2.35.0 extends focus navigation to every panel and keeps it out of gameplay.

## Improvements

- **Panel focus navigation.** Pause, game over, shop rows and filters, settings checkboxes, missions, collection, and Cara Bermain now accept keyboard and gamepad focus, with the first useful button focused when each opens.
- **Shop follows focus.** The shop list scrolls to the focused item.
- **No focus during runs.** Starting a run releases UI focus so Space and A stay jump instead of pressing a menu button.

## v2.34.0

Serantau v2.34.0 makes the main menu navigable by keyboard focus and gamepad D-pad.

## Improvements

- **Menu focus navigation.** Main menu buttons can now receive focus, the MAIN button grabs it when the menu opens, and a thick focus border shows the current choice for arrow keys and D-pad.

## v2.33.0

Serantau v2.33.0 adds Pontianak as the thirteenth area.

## New features

- **Pontianak area.** An equatorial monument silhouette with a globe ring and finial, and choi pan as the special package.

## v2.32.0

Serantau v2.32.0 adds full gamepad support for gameplay and menus.

## New features

- **Gamepad controls.** D-pad and left stick move and jump or slide, A jumps and confirms, B slides or goes back, and Start pauses or resumes.

## v2.31.0

Serantau v2.31.0 adds menu keyboard shortcuts and pause resume confirmation.

## Improvements

- **Menu shortcuts.** In the main menu, M opens missions, C opens collection, S opens settings, H opens Cara Bermain, and T starts the tour.
- **Pause resume confirmation.** Enter, keypad Enter, and Space now resume from the pause panel as well as confirming in the menu and game over.

## v2.30.0

Serantau v2.30.0 adds current-area distance to the pause panel, desktop controls to Cara Bermain, and a T tour shortcut.

## Improvements

- **Pause area distance.** The pause summary now reports meters run in the current area.
- **Desktop controls in how-to.** Cara Bermain now lists arrow and WASD movement, Esc pause, and the T tour shortcut.
- **T tour shortcut.** Pressing T in the main menu starts the weekly tour directly, through Cara Bermain first on a first run.

## v2.29.0

Serantau v2.29.0 shows the streak timer in the HUD and adds run details to the pause panel.

## Improvements

- **Streak timer.** The HUD streak text now shows remaining seconds before the multiplier expires.
- **Pause run details.** The pause panel now also reports best streak, board breaks, and a chase catch when they apply.

## v2.28.0

Serantau v2.28.0 adds a thick outline accessibility setting and a streak expiry cue.

## Improvements

- **Thick outlines setting.** Settings now offer Outline tebal, widening obstacle and package outlines for easier reading at speed.
- **Streak expiry cue.** Losing a streak of five or more now plays a soft falling tone.

## v2.27.0

Serantau v2.27.0 shows your speed in the HUD, total distance in the collection, and adds small haptics.

## Improvements

- **Speed readout.** The distance label now also shows current speed in km/h.
- **Total distance.** Collection stats now include your lifetime distance, formatted in meters or kilometers.
- **Feedback haptics.** Near misses, board recharge, escapes, and truck horns now add a short vibration when haptics are enabled.

## v2.26.0

Serantau v2.26.0 shows house and gate distances in the HUD and records total play time.

## Improvements

- **House distance.** The house direction label now shows meters remaining until the delivery zone.
- **Next gate distance.** The area label at the top now shows meters until the next area gate.
- **Play time total.** Finished runs add their active seconds to a lifetime total shown in the collection stats once recorded.

## v2.25.0

Serantau v2.25.0 adds a Tur Nusantara menu shortcut and keyboard confirmation.

## Improvements

- **Menu tour shortcut.** The main menu grid now has a Tur Nusantara button that starts the weekly tour directly, filling the empty sixth cell.
- **Keyboard confirmation.** Enter, keypad Enter, and Space start a run from the menu and restart from game over on desktop.

## v2.24.0

Serantau v2.24.0 adds run stats to the pause panel and caches sky colors per frame.

## Improvements

- **Pause run summary.** The pause panel now shows distance, run money, deliveries, and score before you choose to resume, restart, or leave.
- **Sky color cache.** Sky palettes are cached by map, time, and half-meter distance bucket instead of rebuilt for every lookup in a frame.
- **Clearer shop board preview.** The preview board now draws over the courier feet so the equipped board skin is visible.

## v2.23.0

Serantau v2.23.0 adds Solo, completing the twelve-area collection grid.

## New features

- **Solo area.** A twelfth area with a Keraton silhouette of a stepped central gate and layered palace roofs, and timlo solo as the special package.

## v2.22.0

Serantau v2.22.0 adds Medan and keeps your best tour score per area.

## New features

- **Medan area.** An eleventh area with an Istana Maimun silhouette of three domes, arched facade, and side towers, and bika ambon as the special package.

## Improvements

- **Tour best per area.** Weekly tour records are now kept per area, so rotating tours no longer overwrite the previous area record in the same save slot.

## v2.21.0

Serantau v2.21.0 rotates the weekly tour through all areas and explains trucks in Cara Bermain.

## Improvements

- **Rotating tour area.** The weekly Nusantara Tour now visits a different area each week by week number, and the missions screen and game over summary name it.
- **Truck and freight how-to.** Cara Bermain now explains oncoming trucks and riding containers and freight cars.

## v2.20.0

Serantau v2.20.0 adds Lombok, records your best distance per area, and compacts the collection into three columns.

## New features

- **Lombok area.** A tenth area with a Mount Rinjani cone silhouette, crater notch, and slope lake, and ayam taliwang as the special package.
- **Best distance per area.** Each run now records how far you got in every area, shown on its collection card.

## Improvements

- **Compact collection grid.** Foods now lay out in three columns, leaving room for all ten areas.

## v2.19.0

Serantau v2.19.0 adds Bali and caches the area accent used by obstacle tints.

## New features

- **Bali area.** A ninth area with a split temple gate silhouette of two stepped towers, gate lanterns at night, and sate lilit as the special package.

## Improvements

- **Cached area accent.** Obstacle and prop tints now reuse the current area accent instead of copying the map dictionary on every draw.

## v2.18.0

Serantau v2.18.0 adds Makassar and varies the music by area as well as time of day.

## New features

- **Makassar area.** An eighth area with a Benteng Rotterdam star-fort silhouette, bastions and a central gate, and coto makassar as the special package.

## Improvements

- **Area music variants.** The music variant now rotates by area plus time of day, so the same hour sounds different in different areas.

## v2.17.0

Serantau v2.17.0 adds Palembang, tints roadside props by area, and fixes pattern row spacing checks for fast trucks.

## New features

- **Palembang area.** A seventh area with an Ampera bridge silhouette of twin towers, cables, and trusses, and pempek as the special package.

## Improvements

- **Tinted roadside props.** Lamp posts, shop roofs, and gantry beams and chevrons now blend toward the current area accent.
- **Lit Jam Gadang clock.** The Bukittinggi tower clock glows at night like the other landmarks.

## Bug fixes

- **Pattern row spacing.** Spawned patterns now carry a row id, so the spacing invariant measures row fronts correctly when a fast truck shares a row with slower obstacles.

## v2.16.0

Serantau v2.16.0 combines milestone and gate banners, tints obstacles by area, and lights landmarks at night.

## Improvements

- **Combined milestone banner.** At a 1000 meter gate the milestone and welcome banners now combine into one line instead of the milestone hiding the area name.
- **Clearer daily streak.** The missions header now reads as a streak length in days.
- **Area-tinted obstacles and houses.** House roofs, overhead banners, truck cabs, and full barriers now blend toward the current area accent.
- **Lit landmarks at night.** Surabaya deck lights, Yogyakarta windows and Tugu lights, Bandung windows, and Semarang arch lights turn on at night.

## v2.15.0

Serantau v2.15.0 adds Semarang, 1000 meter milestones, and a visible daily streak.

## New features

- **Semarang area.** A sixth area with a Lawang Sewu silhouette of arched halls and twin towers, and lumpia as the special package.

## Improvements

- **Distance milestones.** A banner and chime mark every 1000 meters.
- **Daily streak label.** The missions screen now shows your current daily reward day.

## v2.14.0

Serantau v2.14.0 adds continuous rain ambience and a wrapping HUD status row.

## Improvements

- **Rain ambience.** Rain and storm now carry a soft generated rain loop while playing, stronger in storms, following the sound effects setting and stopping on pause, menu, and game over.
- **Wrapping HUD status.** Status effects wrap onto a second line instead of clipping when many are active, and the house label sits below them.
- **Chase in how to play.** Cara Bermain now explains the opening depot chase and what saves you from being caught.
- **Style filter name.** The shop gear filter is renamed from Alat to Gaya to match its uniform, bag, and cap contents.

## v2.13.0

Serantau v2.13.0 adds mission progress bars, distinct collection silhouettes, Bandung footsteps, and a closer truck horn.

## Improvements

- **Mission progress bars.** Each mission card now shows a gold progress bar under its numbers.
- **Collection silhouettes.** Locked foods now show their own grey silhouette instead of the same mystery box, and Surabaya rawon has its own dark bowl icon.
- **Bandung footsteps.** Bandung now has its own generated footstep sound like every other area.
- **Closer truck horn.** Trucks honk once at 40 meters instead of at spawn, so the warning lands when it is actionable.

## v2.12.0

Serantau v2.12.0 adds Bandung as the fifth area and makes Sari's hijab read clearly.

## New features

- **Bandung area.** A fifth area with a Gedung Sate silhouette, cool brick-red accents, and batagor as the special package. The weekly tour stays in Yogyakarta.

## Improvements

- **Sari hijab readability.** Sari now wears a cream hijab with a narrower drape, so it reads as cloth instead of blond hair at run distance.

## v2.11.0

Serantau v2.11.0 makes the weekly tour truly pattern-seeded and clears the HUD status layout.

## Improvements

- **Deterministic tour patterns.** Tour obstacle choices and gaps now use their own seeded generator by pattern count, so roadside props and package rolls cannot shift the weekly course.
- **Music reset in menu.** Returning to the menu resets the adaptive music pitch to its base value.
- **Clearer HUD stacking.** Status effects use one shared text builder and the house direction label sits below them instead of overlapping.
- **Tour record on game over.** Tour runs now show the weekly tour record beside the overall record when one exists.

## v2.10.0

Serantau v2.10.0 makes the shop browsable, the daily bonus visible, and the run score clearer.

## Improvements

- **Shop filters.** Filter the shop by Semua, Kurir, Papan, Alat, or Upgrade instead of scrolling one long list.
- **Accurate daily popup.** The daily reward popup now also shows the bonus rupiah on cycle days 3 and 7.
- **Visible score multiplier.** The HUD shows your permanent score multiplier when it is above x1.
- **Per-area footsteps.** Surabaya and Yogyakarta now have their own generated footstep sounds.
- **Richer game over summary.** The summary now reports board breaks, a chase catch, and tour runs when they apply.

## v2.9.0

Serantau v2.9.0 polishes speed feel, near misses, stumbles, and adaptive pickup and music pitch.

## Improvements

- **Stumble feedback.** Breaking a shield or board now makes the courier stumble briefly before the short invincibility carries the run on.
- **Near miss kick.** Close passes add a small camera shake on top of the whoosh and streak reward.
- **Speed streaks.** Speed lines also appear at high streaks, not only at top speed or while invincible.
- **Rising pickup pitch.** Package pickups climb in pitch with your streak, up to twelve percent higher.
- **Adaptive music pitch.** Music rises slightly at high speed and high streak, and returns to base pitch when the run slows.
- **Closer catch.** When the opening chase ends in a catch, the guard and dog move in close beside the fallen courier.

## v2.8.0

Serantau v2.8.0 adds Yogyakarta and a weekly offline Nusantara Tour challenge.

## New features

- **Yogyakarta area.** A fourth area with a Tugu monument silhouette, warm afternoon colors, and gudeg as the special package.
- **Nusantara Tour.** A weekly seeded Yogyakarta run from the missions screen. The map stays locked for the tour and your best score is kept per week on this device.

## v2.7.0

Serantau v2.7.0 adds collectible couriers, permanent power-up upgrades, and a mission score multiplier.

## New features

- **Courier roster.** Unlock Rio, Nadia, Bima, and Sari with different hair, headwear, skin, and accent colors. All couriers play identically.
- **Permanent upgrades.** Magnet, Drone Kurir, Sepatu Lari, Ojek Tumpangan, and board recharge can rise to level 5 with earned rupiah.
- **Courier score multiplier.** Completed missions raise the permanent score multiplier by 0.1 each, up to x5.
- **Richer daily rewards.** Day 3 of the daily cycle also pays Rp5.000 and day 7 also pays Rp25.000 alongside keys.

## v2.6.0

Serantau v2.6.0 adds oncoming trucks, coupled freight cars, and shaped package routes.

## New features

- **Moving trucks.** Container trucks drive toward the player and must be dodged by lane. A horn warns when one spawns, and passing beside one counts as a near miss.
- **Coupled freight cars.** Two roofable freight cars spawn in one lane with a small gap, so the run continues from one roof to the next.
- **Shaped package routes.** Packages now spawn in zigzag, diagonal, jump arc, and straight patterns guided by lane changes and jumps.

## Bug fixes

- **Row spacing with fast rows.** Truck patterns wait until the closing gap is safe, and schedules account for freight length, keeping the verified minimum row spacing.

## v2.5.0

Serantau v2.5.0 starts every run with a depot guard chase and adds a rechargeable Courier board.

## New features

- **Opening chase.** A depot guard and dog chase the courier through the first 120 meters. Crashing during the chase means caught unless a shield or board saves the run.
- **Courier board.** Every run starts with a board that breaks on one crash and grants brief invincibility. Collect 25 packages to recharge it, and buy cosmetic board skins in the shop.

## Bug fixes

- **Stale banners.** Starting a new run now clears queued banners from the previous run.

## v2.4.0

Serantau v2.4.0 darkens the sky with the weather and draws a lightning bolt with storm flashes.

## Improvements

- **Weather sky tint.** Rain and storm now grey the sky itself following the wet and storm fades, and dim the sun disc, instead of leaving a bright clear sky over a soaked world.
- **Dimmed storm stars.** Stars fade behind storm cover instead of shining at full strength through it.
- **Lightning bolt.** Storm flashes now draw a jagged bolt from the sky to the horizon during the first frames of the flash. Reduce flash still suppresses the whole effect.

## v2.3.1

Serantau v2.3.1 rewards clean container landings and close passes beside containers with streak.

## Improvements

- **Roof landing bonus.** Landing on a container roof from a jump builds streak, rewarding the jump-on move itself.
- **Container near miss.** Passing beside a container now counts as a near miss for streak and whoosh, like other obstacles.

## v2.3.0

Serantau v2.3.0 adds drifting cloud shadows and daytime birds to the world.

## Improvements

- **Cloud shadows.** Soft dark ellipses drift across the ground and road at half the world speed, so the existing clouds finally cast visible shade.
- **Daytime birds.** Three small birds flap across the sky in clear weather, freezing still under reduce motion and resting at night.

## v2.2.0

Serantau v2.2.0 dresses the street with graffiti walls, overhead gantries, container liveries, road texture, and a trailing courier scarf.

## New features

- **Graffiti walls.** Seeded roadside panels with blob-and-arc graffiti in four color schemes, shaded by time and weather like other props.
- **Overhead gantries.** Sign bridges spanning the road with a chevron sign, passing overhead as you run under them.

## Improvements

- **Textured asphalt.** Deterministic light and dark speckles scroll with the road surface, breaking up the flat asphalt.
- **Container liveries.** Containers now tint per spawn seed, so no two look exactly alike.
- **Trailing scarf.** The courier gains a gold scarf ribbon that streams behind the neck and waves with the run (still under reduce motion).
- **Stronger speed streaks.** Edge streaks at high velocity are longer and slightly brighter.

## v2.1.2

Serantau v2.1.2 fixes roof packages being hidden under the container top face.

## Bug fixes

- **Invisible roof packages.** Packages resting on container roofs were sorted by their own position and then overdrawn by the container top face, so they vanished while still collectible. Elevated packages now draw in a final pass above containers, including while flying to the courier.

## v2.1.1

Serantau v2.1.1 puts the courier's shadow and dust on the surface actually being run on.

## Bug fixes

- **Shadow and dust on roofs.** The player shadow, stride dust, landing burst, and lane-change puff were drawn at ground level even while running on a container roof. They now follow the current surface height.

## v2.1.0

Serantau v2.1.0 dresses the roadside with graffiti walls and overhead gantries, and adds small motion details around containers and lane changes.

## New features

- **Graffiti walls and gantries.** Roadside props now include seeded graffiti panels in four color schemes and overhead sign gantries with chevron signs spanning the road.

## Improvements

- **Container ribs.** Container sides gain vertical rib lines following the perspective.
- **Lane-change dust.** Changing lanes now puffs a little dust at the courier's feet.
- **Speed zoom.** The courier grows up to 6 percent at top speed for a subtle sense of rushing forward.
- **High-barrier shadows.** Slide-under signs now cast a ground shadow like the other obstacles.

## v2.0.8

Serantau v2.0.8 shows the key count in the heads-up display.

## Improvements

- **Key counter in HUD.** The top-left panel now shows a key row with its own icon next to distance, run money, and packages, so the revive resource is visible before the game over screen.

## v2.0.7

Serantau v2.0.7 fixes ground-level collection leaking through container roofs.

## Bug fixes

- **Roof collection gates.** While running on a container roof, ground packages and ground power-ups passing underneath are no longer collected through the container. Roof packages and magnet collection still work from the top.

## v2.0.6

Serantau v2.0.6 caps concurrent money popups and syncs the design document with the shipped systems.

## Bug fixes

- **Popup cap.** Earned-money popups are now capped at six concurrent labels, with the oldest dismissed first, instead of growing without bound in dense moments.

## v2.0.5

Serantau v2.0.5 gives the new power-ups their own icons and draws the drone carrying you.

## Improvements

- **Distinct power-up icons.** Drone, running shoes, and mystery package pickups now draw their own symbols (quadcopter, shoe, gift box) in distinct colors instead of reusing the magnet icon.
- **Visible drone.** While flying, a small quadcopter with spinning rotor blur hovers above the courier on tethers, bobbing gently (static under reduce motion).
- **Glowing sneakers.** The courier's shoes brighten to light gold while Sepatu Lari is active, so the boost reads at a glance.

## v2.0.4

Serantau v2.0.4 hardens save loading against corrupt mission data and fades containers in from their near end.

## Bug fixes

- **Corrupt missions crash.** A save whose missions field was not an array aborted loading with a cast error. It is now reset to empty and refilled with three missions like any other corrupt field.
- **Container pop-in.** Containers entered the draw list by their far end, so a 12 m container appeared suddenly a dozen meters later than its front face should. Visibility and fade now use the near end like every other object.

## v2.0.3

Serantau v2.0.3 fixes streak counting at full capacity and packages left floating when their container breaks.

## Bug fixes

- **Streak at full stack.** Packages collected while already carrying 10 no longer build streak, since they add nothing to the load. Counted pickups and special packages still do.
- **Floating roof packages.** When a container breaks (for example through a shield side hit), packages resting on its roof now drop to ground level instead of floating at roof height in mid-air.

## v2.0.2

Serantau v2.0.2 fixes drone collection rules so high flight only gathers airborne packages.

## Bug fixes

- **Drone collection gates.** While flying high, ground packages and ground power-ups are no longer collected from the air; only airborne packages (and anything the magnet pulls in) are gathered. Delivery throws also now start from the courier's actual elevated position on containers and during flight.

## v2.0.1

Serantau v2.0.1 is a CI reliability patch with no gameplay changes.

## Bug fixes

- **Smoke gate false positive.** The CI smoke step failed on Godot's shutdown-time "resources still in use at exit" report for the preloaded UI fonts. That single known-benign line is now excluded; every other error still fails the build.

## v2.0.0

Serantau v2.0.0 brings the surfer-style systems home: rideable containers, a delivery drone, super shoes, mystery packages, a streak multiplier, daily rewards, and a third city. Everything is original to this game and stays fully offline.

## New features

- **Rideable containers.** Roll up a container ramp or jump onto its roof, run along the top collecting packages placed there, and drop off the far end.
- **Drone Kurir.** Fly over every obstacle for 4 seconds while a line of airborne packages streams past.
- **Sepatu Lari.** Six seconds of higher, longer jumps.
- **Paket Misteri.** A surprise package that pays rupiah, a key, or a random power-up.
- **Streak multiplier.** Consecutive pickups, near misses, and deliveries build a streak that multiplies delivery pay up to x2. It decays after 4 idle seconds.
- **Daily rewards.** The first run of each day grants keys on a 7-day cycle, tracked offline by date.
- **Surabaya.** A third area with the Suramadu bridge skyline and rawon as its special food, rotating with Bukittinggi and Jakarta every 500 m.

## v1.24.0

Serantau v1.24.0 adds an offline missions system with keys and a one-per-run revive, adapted as original features for this game. Everything stays offline with no purchases.

## New features

- **Courier missions.** Three active missions (distance, deliveries, packages, runs, best score) track progress across runs from a rotating pool of eight. Completing one pays rupiah and keys, and a replacement mission rolls in automatically. Progress lives in the Misi panel on the main menu.
- **Keys and revive.** Missions award keys. On a crash with at least one key, the game over screen offers "Hidupkan Lagi (1 Kunci)": spend the key to resume the same run once, breaking through the obstacle that felled you with 3 seconds of invincibility. Run stats are recorded once, when the run truly ends.

## v1.23.0

Serantau v1.23.0 stills the last animated pickups and the cart blink lights under the accessibility settings. Gameplay rules are unchanged.

## Improvements

- **Steady cart lights.** The blinking corner lights on full barriers now hold steady gold when reduce flash or reduce motion is on, instead of toggling about once per second.
- **Still pickups.** Packages and power-ups no longer bob, and the special package star no longer rotates, when reduce motion is on. Their positions and collection rules are unchanged.

## v1.22.0

Serantau v1.22.0 extends the reduce motion setting to the last two moving interface elements. Gameplay rules are unchanged.

## Improvements

- **Still menu button.** The pulsing MAIN button now holds its base scale when reduce motion is on, returning to its pulse when the setting is off.
- **Still money popups.** Earned-money popups now fade in place under reduce motion instead of rising, while keeping their fade timing.

## v1.21.0

Serantau v1.21.0 fades rain, puddles, and storm leaves with the weather itself instead of switching them at the weather boundary. Gameplay rules are unchanged.

## Improvements

- **Faded weather particles.** Rain streak alpha and slant, storm leaf opacity, and puddle opacity now interpolate with the wet and storm fades. Puddles also dry out gradually when the sky clears instead of vanishing in one frame.

## v1.20.0

Serantau v1.20.0 blends the night view distance and every night cue through the same transitions as the sky. Gameplay rules are unchanged.

## Improvements

- **Blended view distance.** Effective view now lerps from 70 m to the 55 m night distance by the night factor, instead of shrinking 15 m in one frame at the segment boundary. The gate fade uses the same blended value.
- **Blended night cues.** Road edge glow, obstacle outline color and width, house windows, street lamp halos, and the courier lamp cone now follow the night and storm fades instead of switching at the phase boundary.

## v1.19.0

Serantau v1.19.0 blends object shading and horizon fog through time-of-day changes instead of snapping at segment boundaries. Gameplay rules are unchanged.

## Improvements

- **Blended time shading.** The sky already blended between time palettes over the last 15 percent of each segment, but ground and object shading still jumped at the boundary. Shading now follows the same blend, so evenings ease in and nights deepen gradually.

## v1.18.0

Serantau v1.18.0 blends weather shading over time instead of snapping between clear, rain, and storm palettes. Gameplay rules are unchanged.

## Improvements

- **Blended weather shading.** Ground, objects, and landmarks now ease into rain and storm shading over about a second, matching the rain overlay fade that already transitioned smoothly. Clearing skies dry out the same way.

## v1.17.0

Serantau v1.17.0 softens the horizon fog and smooths the moon transition into night. Gameplay rules are unchanged.

## Improvements

- **Graded horizon fog.** Night and weather fog now draw as six stacked strips with a parabolic alpha profile, strongest at the horizon line and fading to nothing at both edges, instead of one rectangle with hard top and bottom borders.
- **Twinkling stars.** Night stars gently shimmer with per-star phase and speed. The shimmer stops completely when reduce motion is on.
- **Growing crescent.** The moon shadow now slides in gradually as night falls, so the crescent grows out of the full moon instead of popping in at the halfway point.

## v1.16.0

Serantau v1.16.0 makes storms look as wet as rain and stills the house lane highlight under reduce motion. Gameplay rules are unchanged.

## Improvements

- **Wet storms.** Storms now spawn road puddles and splash particles just like rain, slightly stronger, instead of only streaks and leaves.
- **Steady house highlight.** The pulsing highlight on the delivery lane holds a constant alpha when reduce motion is on, matching the house halo, pulse, and arrow handled in earlier passes.

## v1.15.0

Serantau v1.15.0 shows both shop item colors on their swatches and adds speed-streak and night-gate QA scenes. Gameplay rules are unchanged.

## Improvements

- **Two-tone shop swatches.** Each shop row swatch now shows the item accent color as a bottom band under the main color, matching the two-color previews on uniforms, bags, and caps.
- **More capture coverage.** The QA harness gained speed-streaks and night-gate scenes. The night gate scene initially captured morning because setting the clock after run start let the time segment wrap it; aligning the segment in the harness fixed the scene.

## v1.14.0

Serantau v1.14.0 fades the map gate in like every other distant object, caps particle bursts, and varies short sound pitches. Gameplay rules are unchanged.

## Improvements

- **Fading gate.** The gate posts, banner, and destination name now fade in over the same distance band as obstacles and houses instead of popping into view at the spawn range. Close-up appearance is unchanged.
- **Capped particles.** Burst particles are capped at 220 alive so dense moments (magnet sparkles plus delivery and crash bursts) can never grow the particle list without bound.
- **Varied short sounds.** Jump, slide, whoosh, pickup, and landing sounds now vary in pitch by up to 6 percent per play, like footsteps already did, so repeated actions sound less identical.

## v1.13.0

Serantau v1.13.0 makes the volume slider thumbs easy to grab and tidies the deferred save flag on data reset. Gameplay rules are unchanged.

## Improvements

- **Bigger slider thumbs.** Volume sliders now use a generated 44 px grabber in the game palette (teal rim, gold ring, cream center) instead of the tiny default theme dot, so the drag target is easy to hit by touch. The texture is cached and shared by both sliders.

## v1.12.0

Serantau v1.12.0 labels the map gate banner with the area you are about to enter. Gameplay rules are unchanged.

## Improvements

- **Named gate banner.** The gate banner now shows the destination area name in its accent color, so the welcome banner after crossing matches the sign you just ran under. The destination is picked when the gate first becomes visible and crossing uses that same pick.
- **Gate capture scene.** The QA capture harness gained a gate approach scene so the banner can be visually checked every release.

## v1.11.0

Serantau v1.11.0 fixes the airborne crash pose and stops volume sliders from rewriting the save file on every drag tick. Gameplay rules are unchanged.

## Improvements

- **Grounded crash pose.** Crashing while airborne now slams the courier to the road instead of leaving the fallen pose frozen at jump height, and the fallen body keeps its bag and carried packages visible. The capture harness gained a crash-while-carrying scene to lock this in.

## Bug fixes

- **Floating crash.** The crash state froze jump height, so an airborne crash drew the fallen courier floating up to 1.24 m above the road until the game-over panel appeared.
- **Save write churn.** Dragging a volume slider rewrote the whole JSON save on every value tick. Values now update in memory during the drag and flush to disk once on release, on backgrounding, or on focus loss.

## v1.10.0

Serantau v1.10.0 extends the reduce motion setting to the delivery house and weather particles, and removes a doubled slide sound. Gameplay rules are unchanged.

## Improvements

- **Calm house cues.** The delivery house scale pulse and bouncing arrow now hold still when reduce motion is on, matching the halo, speed streaks, and panel fades that already respected the setting.
- **Still rain under reduce motion.** Rain streaks and storm leaves freeze in place when reduce motion is on, so the weather still reads without the constant movement.

## Bug fixes

- **Doubled slide sound.** Pressing slide mid-air while slamming down played the slide sound at the press and again on landing. It now plays once, when the slide actually starts on the ground.

## v1.9.0

Serantau v1.9.0 makes the package magnet visibly pull packages into your hands and varies the roadside trees. Gameplay rules are unchanged.

## Improvements

- **Flying magnet packages.** Packages from other lanes now bend toward you from 12 m out, sparkle as they close in, and collect on arrival instead of vanishing at the collection line. The dormant flying-package path in the world code is now actually used.
- **Varied trees.** Each roadside tree carries its own seed, so trunk height, canopy size, and leaf shade differ from tree to tree instead of repeating one silhouette.

## v1.8.0

Serantau v1.8.0 smooths the music transitions and gives weather changes and map gates their own sounds. Gameplay rules are unchanged.

## Improvements

- **Crossfaded music.** The time-of-day music arrangement now fades out and back in over about half a second instead of cutting instantly at the phase change.
- **Weather sound.** Weather warnings and arrivals now play a soft noise swell. The world already reported these moments; they were silent until now.
- **Gate whoosh.** Crossing into a new area now plays a whoosh under the welcome banner, matching the safe window that follows.

## v1.7.0

Serantau v1.7.0 adds a landing sound, details the courier bag, guards the data reset, and fixes power-up spawns inside full barriers. Gameplay rules are unchanged.

## Improvements

- **Landing thud.** Touching down from a jump now plays a soft low thud under the landing dust and squash, so landings have weight. It respects the effects volume and mute settings.
- **Detailed courier bag.** The bag now draws crossed straps and a front pocket outline instead of two flat tones.
- **Self-disarming reset.** The two-step data reset disarms itself after 4 seconds, so an armed reset can no longer sit waiting indefinitely behind the settings screen.

## Bug fixes

- **Unreachable power-ups.** Power-ups could spawn on the same lane and distance as a full barrier, making them collectible only by crashing. They now shift away from full barriers exactly like packages do. Found by a 50-seed spawn safety test.

## v1.6.0

Serantau v1.6.0 adds a delivery throw pose and surface footsteps, deepens the horizon layers, and fixes obstacle spacing after map gates found by a new spawn soak test. Gameplay rules are unchanged.

## Improvements

- **Throw pose.** On a successful delivery the arm on the house side raises outward in a follow-through while the packages arc to the door.
- **Layered horizons.** Bukittinggi gains a paler mountain ridge behind its hills, and Jakarta gains a farther, lighter skyline behind the main buildings.
- **Clearer nights.** Obstacle outlines draw 1.6 times thicker at night and in storms, and a pulsing gold halo rings the delivery house once it enters throw range. The pulse is steady when reduce motion is on.
- **Surface footsteps.** Strides now sound softer on Bukittinggi grass and heavier on Jakarta asphalt, following the current map.

## Bug fixes

- **Gate spacing.** After a map gate, the first newly spawned obstacle row could land almost on top of the previous pushed-back row, leaving nearly no reaction gap at speed. Spawning now resumes 15 m later so the usual row spacing is kept. Found by a 3,600-step spawn soak test that also locks jump buffering and slide-after-landing behavior.

## v1.5.1

Serantau v1.5.1 is a small consistency pass over countdowns, navigation sounds, and the shop preview. Gameplay rules are unchanged.

## Improvements

- **Whole-second power-up countdowns.** The HUD now shows remaining ojek and magnet time as whole seconds ("Ojek 6 dtk") instead of a decimal point format that clashed with the comma style used elsewhere in the Indonesian UI.
- **Audible back navigation.** Esc, P, and the Android back button now play the same click and back sounds as the on-screen buttons when pausing, resuming, and returning to the menu.
- **Livelier shop preview.** The equipped-outfit courier now bobs gently in the shop preview. The bob stops completely when reduce motion is on.

## v1.5.0

Serantau v1.5.0 completes delivery-attempt feedback and polishes the shop and collection screens. Gameplay rules are unchanged.

## Improvements

- **Wrong-lane feedback.** Throwing toward a house while running in the wrong lane now shows a "Pindah ke jalur rumah dulu." banner and plays the miss tone. That attempt was previously silent.
- **Audible volume sliders.** Releasing a volume slider now plays a click preview at the newly set effects volume, so the result is heard immediately.
- **Clearer undiscovered foods.** Undiscovered collection entries now show an outlined mystery package with a question mark instead of three faded chips, and food icons grew from 54 px to 76 px tall.
- **Larger shop preview.** The equipped-outfit courier in the shop is drawn bigger so uniform, bag, and cap colors are easier to judge before buying.

## v1.4.0

Serantau v1.4.0 polishes the world rendering, character poses, HUD icons, and delivery feedback. Gameplay rules are unchanged.

## Improvements

- **Smoother sky and skyline.** The sky gradient now blends through 48 steps instead of 10 visible bands, Jakarta buildings vary subtly in shade, and the Bukittinggi hills gain a shaded facet on one slope.
- **Clearer jump and slide poses.** Airborne legs now tuck in an asymmetric stride, and sliding feet extend low and wide instead of hiding behind the bag, so both poses read clearly from behind.
- **Bigger HUD icons.** The coin is now a filled disc with a center dot, and both HUD icons grew from 26 px to 34 px.
- **Miss feedback sound.** Passing a delivery house without delivering and throwing too early now play a soft descending miss tone. Both cases were silent before.

## v1.3.1

Serantau v1.3.1 is a small interface polish pass. Gameplay is unchanged.

## Improvements

- **Clearer toggles.** Settings checkboxes now draw large filled and outline boxes matched to the text size, with a wider gap before the label, instead of the tiny default theme icons.
- **Centered collection.** The food collection now sits in the center of the screen like Settings and How to Play, instead of leaving the middle empty. Its unused scroll container was removed because the collection has two foods by design.

## v1.3.0

Serantau v1.3.0 is a perfection pass over readability and consistency, plus updated build tooling. Gameplay is unchanged.

## Improvements

- **Readable settings.** Checked options now keep the same dark text color as unchecked ones. Music, sound effects, and vibration labels previously faded to near-white when their toggle was on.
- **Centered panels.** Settings and how-to-play content now sit in the center of the screen instead of leaving the lower half empty.
- **Even sample loudness.** The eight Kenney samples are now RMS-matched with a peak ceiling, so the delivery and unlock jingles no longer hit harder than the power-up sweeps.

## Bug fixes

- **Invisible settings labels.** The checked-state font color was missing, so the three default-on toggles were almost unreadable on the cream panel.

## v1.2.0

Serantau v1.2.0 upgrades the interface typeface and core sound effects with free licensed assets. Gameplay is unchanged.

## Improvements

- **Baloo 2 typeface.** Menus, HUD text, buttons, and settings now use Baloo 2, SemiBold for body text and ExtraBold for panel titles. The fonts are subsetted to the characters the UI uses, so they add only about 84 KB.
- **Sampled sound effects.** Clicks, the delivery and unlock jingles, the three power-up sweeps, and the crash thud now use Kenney samples under CC0, credited in `assets/audio/CREDITS.txt`. Music, footsteps, jumps, and other very frequent feedback stay generated in code.

## v1.1.0

Serantau v1.1.0 is a deep polish pass over gameplay feel, world, interface, and audio, still with the same feature set.

## New features

- **Volume controls.** Music and effects now have their own sliders in Settings, plus a reduce motion toggle for screen shake, streaks, and panel transitions.

## Improvements

- **Richer obstacle patterns.** Each distance tier has more checked patterns, three guided patterns teach jump, slide, and lane changes at the start of every run, and pattern density now follows a distance curve.
- **Clearer banners.** Weather warnings outrank map and time announcements through a small priority queue, so important messages are never overwritten.
- **Livelier character.** Two-segment limbs, body bob and speed lean, lane-change banking, squash and stretch, blended slide poses, a springy package stack, a celebration hop on delivery, and shop accent colors worn on the uniform, bag, and cap.
- **Living world.** Sky colors and the sun or moon now blend smoothly across time phases, nights gain stars and lit Jakarta windows, Bukittinggi gains rice terraces, rain brings puddles and splashes, and storms blow leaves across the road.
- **Polished interface.** Panels fade in, HUD rows gain coin and package icons, the shop previews the equipped outfit on a courier bust, collection cards draw the regional foods, and the game over screen counts up its statistics with a new record celebration.
- **Motivated audio.** Four music arrangements follow the time of day, footsteps follow the stride, throws and near misses whoosh, and each power-up has its own motif.

## v1.0.3

Serantau v1.0.3 is a visual and animation overhaul of the existing gameplay.

## Improvements

- **Readable distance.** Ground position, road width, and object scale now share one perspective curve, so an obstacle's apparent size always matches how far away it is.
- **Living player animation.** Two-segment limbs with knee and elbow bends, body bob and forward lean, banking into lane changes, squash on landing, stretch on jumps, smoothly blended slide poses, and a package stack that lags behind movement.
- **Living road.** Moving grass bands, edge stripes, denser roadside props, faster cloud parallax, speed streaks at high speed, fading horizon spawns, and packages that visibly arc from your back to the delivery house.
- **Game-like main menu.** The full world shows behind the title lockup, with wallet and record chips, a pulsing gold MAIN button with a play icon, and icon pill buttons for help, shop, collection, and settings.

## Bug fixes

- **First swipe delay.** The first lane change after starting a run no longer waits for the lane timer.

## v1.0.2

Serantau v1.0.2 is a performance and Android integration pass over the existing feature set.

## Improvements

- **Lighter downloads.** Android releases now ship as separate arm64-v8a and armeabi-v7a APKs at roughly half the universal APK size.
- **Deeper Android integration.** HUD and panels respect display cutout safe areas, music suspends while paused or backgrounded, and launcher icons use adaptive foreground, background, and monochrome variants with a branded splash icon.
- **Smoother frames.** Ellipse drawing no longer allocates per frame, the world does not redraw while paused, HUD text updates only when values change, and item pickup is blocked during the crash animation.

## v1.0.1

Serantau v1.0.1 polishes the brand mark for sharper rendering at small sizes.

## Improvements

- **Polished logo.** Bolder mark strokes, a larger gold diamond, a readable subtitle, balanced lockup margins, and the same bold strokes in the app icon.

## v1.0.0

Serantau v1.0.0 is a complete offline Android endless runner about stacking and delivering packages across Indonesia.

## New features

- **Three-lane runner.** Swipe or keyboard controls for lanes, jumping low obstacles, and sliding under high ones.
- **Package delivery.** Stack up to 10 packages, throw them to highlighted houses, and earn stacking, time, and weather bonuses.
- **Two areas.** Bukittinggi and Jakarta swap every 500 meters through welcome gates with area-specific special packages.
- **Time and weather.** Morning, noon, evening, and night combine with clear, rain, and storm cycles that pay delivery bonuses.
- **Power-ups.** Ride invincible with Ojek Tumpangan, block one crash with Jas Hujan, or pull packages with Magnet Paket.
- **Shop and collection.** Spend local rupiah on cosmetic uniforms, bags, and caps, and unlock keripik sanjai and kerak telor.
- **Local progress.** Wallet, records, cosmetics, collection, and settings save offline on the device.

## Improvements

- **Signed native builds.** Tagged releases publish a signed Android APK and a Windows exe built by CI.
- **Original identity.** The supplied Serantau logo and icon are used in the menu, boot splash, and Android launcher icon.
- **Zero-cost audio.** Music and sound effects are generated in code, so the APK ships with no paid asset packs.
