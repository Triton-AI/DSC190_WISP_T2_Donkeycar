# Yellow 1/10 DonkeyCar — AKS Sensor Fusion Testbed

This is the repo for UCSD DSC 190 / ECE-MAE 148 Team 2 (AKS), Winter–Spring 2026. It covers everything you need to get the yellow car running — hardware wiring, software setup, both driving modes, and the Docker stack. If you're handing this off to the next team, start here.

The car runs two ways: a deep-learning CNN pilot trained on OAK-D camera data, and a GPS+IMU sensor-fusion path follower. The course's standard path following uses the Point One Nav with RTK corrections. Our main contribution this quarter is a low-cost alternative: a SkyTraq PX1172RH fused with the OAK-D's onboard BNO086 IMU, which gets path following working without the RTK relay. Both modes ship in this repo.

## What we built

The Autonomous Karting Series (AKS) uses full-scale electric go-karts. This 1/10-scale DonkeyCar is a testbed — we develop and validate autonomy software here before it moves to the kart. Deep learning and GPS path following are both first-class modes.

The sensor fusion is worth understanding before you dig in. The SkyTraq gives NMEA fixes at ~10 Hz but has no IMU. The OAK-D Wide Pro has a BNO086 IMU on the board that runs at 50 Hz. Our custom part `GpsImuFusedOakd` runs a 5-state Kalman filter that reads the IMU out-of-band through depthai (not on the DonkeyCar part bus) and fuses it with the GPS fixes to produce a smooth origin-relative `pos/x, pos/y` in metres. The stock DonkeyCar path-follow chain consumes those values unchanged.

One practical constraint: depthai allows only one host connection to the OAK-D at a time. If two parts both try to open the device, you get an `X_LINK_ERROR`. The fusion part owns the device. See [Tips and Future Work](docs/08-tips-and-future-work.md) for the full story.

## Hardware

| Device | Interface | Baud / notes |
|---|---|---|
| Raspberry Pi 5 (8 GB, Bookworm 64-bit, Python 3.11) | — | runs donkeycar 5.2.0 in `~/env` |
| OAK-D Wide Pro camera + BNO086 IMU | USB 3 | depthai 2.30.0.0 |
| SkyTraq PX1172RH GPS (CP2102 bridge) | `/dev/ttyUSB0` | NMEA @ 115200 |
| VESC motor controller | `/dev/ttyACM0` | 115200 |
| Logitech F710 gamepad | `/dev/input/js0` | wireless USB dongle |

Device paths like `/dev/ttyUSB0` are the defaults. After running `setup-host.sh` (see below), udev symlinks (`/dev/donkey-gps`, `/dev/donkey-vesc`) make things more stable. To find your exact device nodes before that's done, run:

```bash
ls /dev/serial/by-id/
```

## Repository layout

```
src/configurations/   four car apps: deeplearning, deeplearning_fused,
                      pathfollowing, pathfollowing_fused
                      each has its own manage.py and myconfig.py
src/parts/            custom DonkeyCar parts (OAK-D+IMU, GPS/IMU fusion, joystick)
src/patches/          patched donkeycar library files baked into the Docker image
src/tools/            hardware probe scripts + container entrypoint
docs/                 eight topic docs (hardware → tips)
Dockerfile            multi-stage build; final stage = wi26-donkeycar:latest
docker-compose.yaml   five runtime profiles: dl, stock, fused, dl-fused, dev
```

A common footgun: when you run host-native (outside Docker), the car imports parts from donkeycar's installed site-packages at `~/env/lib/python3.11/site-packages/donkeycar/parts/`, not from `src/parts/`. Editing `src/parts/` does nothing for a host-native run. If you want your changes live on the car without Docker, copy the files there or reinstall the package. `src/parts/` and `src/patches/` exist to feed the Docker image.

## Quickstart

### Option A — host-native (no Docker)

Faster for development, and how we do most driving on the Pi.

```bash
# activate the venv
source ~/env/bin/activate

# pick a mode and drive
cd src/configurations/pathfollowing_fused
python manage.py drive
```

Available modes: `deeplearning`, `deeplearning_fused`, `pathfollowing`, `pathfollowing_fused`.

For path following you need open sky — the GPS will report no-fix indoors, nothing will record. Go outside.

### Option B — Docker

Run this once on the Pi to create udev symlinks and set up groups:

```bash
sudo ./setup-host.sh
```

Copy the example env file and fill it in:

```bash
cp .env.example .env
# edit .env — leave the Polaris fields blank (the SkyTraq needs no RTK);
# set PI_HOSTNAME / PI_USERNAME only if yours differ from the defaults
```

Build the image (first build is slow, 20+ minutes on the Pi):

```bash
docker compose build
```

Then run with the profile you want:

```bash
docker compose --profile dl        up   # deep-learning CNN pilot
docker compose --profile stock     up   # path-follow, straight NMEA
docker compose --profile fused     up   # path-follow + GPS/IMU fusion
docker compose --profile dl-fused  up   # CNN + fusion telemetry
docker compose --profile dev       up   # interactive shell
```

Stop with `Ctrl-C`, then `docker compose down`.

## Documentation

| Doc | What's in it |
|---|---|
| [01 — Hardware and VESC](docs/01-hardware-and-vesc.md) | Physical assembly, wiring, VESC motor controller config |
| [02 — Pi and Software Setup](docs/02-pi-and-software-setup.md) | OS image, Python venv, donkeycar 5.2.0 install, version pins |
| [03 — DonkeySim Setup](docs/03-donkeysim-setup.md) | Running the DonkeyCar simulator on macOS / Ubuntu VM |
| [04 — Deep Learning](docs/04-deep-learning.md) | Collecting training data, training the CNN, deploying to the car |
| [05 — Path Following](docs/05-path-following.md) | Recording a path, tuning PID, running a follow loop — covers both the original Point One Nav (course-standard) and this car's SkyTraq setup |
| [06 — GPS and Sensor Fusion](docs/06-gps-and-sensor-fusion.md) | SkyTraq wiring + config, `GpsImuFusedOakd` Kalman filter; Point One Nav bring-up is in doc 05 and the reference docs |
| [07 — Docker](docs/07-docker.md) | Dockerfile walkthrough, compose profiles, rebuild workflow |
| [08 — Tips and Future Work](docs/08-tips-and-future-work.md) | Gotchas we hit, the OAK-D ownership rule, GPS fix tips, what to tackle next |

**Reference docs** — the original UCSD ECE/MAE 148 course documentation (screenshots stripped, credentials removed) is preserved under [`docs/reference/`](docs/reference/). It covers the Point One Nav setup, the UCSD Robocar guide, and the VESC setup walkthrough from the course TAs.

## See also

- [GPS and Sensor Fusion](docs/06-gps-and-sensor-fusion.md) — the core technical contribution this quarter
- [Docker](docs/07-docker.md) — if you want a reproducible build instead of fighting dependency versions by hand
- [Tips and Future Work](docs/08-tips-and-future-work.md) — read this before your first outdoor run

---

DSC 190 / ECE-MAE 148 — Team 2 (AKS)
<!-- team members: add names here -->
