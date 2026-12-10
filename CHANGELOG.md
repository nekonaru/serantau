# Changelog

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
