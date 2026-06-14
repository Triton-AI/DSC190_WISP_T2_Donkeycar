# Reference documentation

These are the original UCSD ECE/MAE 148 course documents, reproduced here so the next team has them in one place alongside our build notes. We did not write them — credit goes to the course staff (Prepared by Jack Silberman Ph.D. and UCSD IAs) and to the students who contributed fixes over the years. Attribution inside each file is preserved as written.

Two things were changed before checking these in:

- **Embedded screenshots were stripped.** The originals were ~8 MB of base64-encoded PNGs inline. We replaced each one with a short `*(screenshot omitted)*` placeholder so the files are readable in a text editor and small enough to commit. Alt text is kept where present.
- **Credentials were removed.** The Polaris RTK username/password table, the lab WiFi passwords, the default `pi`/`jetson` passwords, and a few car-local hostnames and LAN IPs were replaced with placeholders. Course staff distribute the real values in class; we are not republishing them on a public repo.

If something here looks like a credential we missed, please open an issue.

## Files

### `ece-mae-148-ta-documentation.md`
Course TA guide for the Raspberry Pi 5 build: SD card imaging, WiFi setup, SSH, Docker install, DonkeyCar 5.2.x install, VESC + OAK-D wiring, and the full PointOne Nav + DonkeyCar GPS path-following walk-through.

Cited from:
- [`docs/05-path-following.md`](../05-path-following.md), Setup A (Point One Nav) — the "GPS Laps Documentation: PointOneNav & DonkeyCar Setup" section is the canonical course recipe we link to.
- [`docs/01-hardware-and-vesc.md`](../01-hardware-and-vesc.md) — for the Pi imaging and VESC bring-up references.

### `ucsd-robocar-guide.md`
The long-form UCSD Robocar guide. Covers the history (Jetson Nano → Pi 5), Linux setup, DonkeyCar install on both Jetson and Pi, OpenCV build, joystick config, training pipeline, and a separate Point One Nav setup section. Older than the TA doc, with more depth and more historical context.

Cited from:
- [`docs/05-path-following.md`](../05-path-following.md), Setup A — the "How to Plug PointOneNav to Donkeycar" section is referenced alongside the TA doc's walk-through.
- [`docs/06-gps-and-sensor-fusion.md`](../06-gps-and-sensor-fusion.md) — for background on the original GPS path-following stack that our SkyTraq + IMU approach runs adjacent to.

### `vesc-setup-instructions.md`
The standalone VESC bring-up guide: which firmware to use, motor detection, throttle/steering scaling, and the wiring between VESC, motor, servo, and SBC.

Cited from:
- [`docs/01-hardware-and-vesc.md`](../01-hardware-and-vesc.md) — the authoritative procedure for first-time VESC firmware flash and motor calibration.
- [`docs/05-path-following.md`](../05-path-following.md) — referenced where the path-follower's `DRIVE_TRAIN_TYPE = "VESC"` config is set.
