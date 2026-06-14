# Docker Setup

We built the Docker stack so the next team doesn't have to fight version conflicts between depthai, donkeycar, and TensorFlow on a fresh Pi. Getting those three to agree on a Pi 5 without pinning everything is a real time sink — the image handles it. This doc covers what's in the stack and how to get it running.

---

## One image, not four

Before anything else: there is one Docker image (`wi26-donkeycar:latest`). There is no separate image per car mode. The repo directory contains a Dockerfile plus source folders — that's the build context (the recipe and ingredients), not four alternative images.

You build once. You pick the mode at run time by passing a `--profile` flag to `docker compose`. Same image, different entry-point command and device mappings.

---

## What the image contains

The Dockerfile has four stages:

| Stage | What it does |
|---|---|
| `base` | System deps shared by every stage (libhdf5, libusb, GL libs, i2c-tools, etc.) |
| `builder` | Pip-installs all the heavy wheels into `/install` |
| `runtime` | Copies `/install` from builder, then layers in our patches + custom parts + all four car-mode directories |
| `dev` | Extends runtime with ipython, ipdb, and pytest for iteration |

The builder stage pins the fragile stack:

```
donkeycar[pi]==5.2.0
depthai==2.30.0.0
tensorflow-aarch64==2.15.1
pyubx2==1.3.0
pynmea2==1.18.0
utm==0.8.1
pyserial==3.5
```

Do not loosen those pins without testing. depthai and donkeycar have a history of silent API breaks between minor versions.

The builder stage also clones the UCSD `quectel` repo and installs its `p1_runner`. Running path following with the original course-standard Point One Nav receiver is a fully supported mode — the `stock` profile can drive it — so we bundle the tooling in the image rather than making a future team install it by hand inside the container. (We removed the vendored copy from the repo to keep it lean; the build pulls a fresh clone at build time.) The SkyTraq doesn't need `p1_runner` at all, but it costs nothing to have it present.

After the wheels land, the runtime stage applies two layers on top of the pip-installed donkeycar:

1. Patches — files from `src/patches/donkeycar/` overwrite the stock `oak_d.py` and `tub_v2.py` with UCSD upstream fixes.
2. Custom parts — `oak_d_with_imu.py`, `gps_imu_fused_oakd.py`, and `my_joystick.py` from `src/parts/` drop in as new files.

All four car-mode directories (`deeplearning`, `deeplearning_fused`, `pathfollowing`, `pathfollowing_fused`) land under `/opt/car/` inside the image. The build runs a quick import sanity check at the end — if `OakDWithImu` and `GpsImuFusedOakd` import cleanly, the layers applied correctly.

One gotcha worth knowing: `src/parts/` only affects the Docker image. When you run the car host-native (outside Docker), Python imports from `~/env/lib/python3.11/site-packages/donkeycar/parts/`. Editing `src/parts/` does nothing in that case. See [Software Setup](02-pi-and-software-setup.md) for the host-native path.

---

## Runbook

Run these in order. The compose profiles depend on `/dev/donkey-*` symlinks that `setup-host.sh` creates — skip step 1 and step 4 fails with confusing device errors that look unrelated.

### Step 1 — Bootstrap the host (once)

```bash
sudo ./setup-host.sh
```

The script is idempotent — safe to re-run. It does five things:

1. Installs apt baseline (curl, git, i2c-tools, joystick, jstest-gtk, usbutils)
2. Installs the Docker engine and compose plugin if not already present
3. Adds your user to the `docker`, `dialout`, `plugdev`, `input`, `video`, `i2c`, and `gpio` groups
4. Copies udev rules from `src/host/udev/` into `/etc/udev/rules.d/` and reloads — this creates the `/dev/donkey-*` symlinks
5. Enables I2C in `/boot/firmware/config.txt` (adds `dtparam=i2c_arm=on` if missing)

If I2C wasn't already on, the script will tell you to reboot. Do it.

After the script finishes, log out and back in (or run `newgrp docker`) so the group changes take effect before you try `docker compose build`.

Verify the symlinks are there:

```bash
ls -l /dev/donkey-*
# expect: donkey-gps, donkey-vesc
```

### Step 2 — Fill in `.env`

The script copies `.env.example` to `.env` if `.env` doesn't already exist. Open it:

```bash
nano .env
```

Fields to fill in:

- `PI_HOSTNAME` — hostname for the Pi on your network (`donkeycar.local` works with mDNS)
- `PI_USERNAME` — your Pi username (default `pi`)
- `VESC_MAX_SPEED_PERCENT` — start at `0.5` until PID is tuned
- `WEB_CONTROL_PORT` — default `8887`
- `POLARIS_DEVICE_ID` / `POLARIS_PASSWORD` — these are for the Point One Nav RTK path (see [Path Following](05-path-following.md) Setup A and [reference/ece-mae-148-ta-documentation.md](reference/ece-mae-148-ta-documentation.md)); running the original course setup in Docker requires them. If you're on the SkyTraq, the receiver doesn't use RTK corrections, so leave both blank
- `ROS_DOMAIN_ID` — leave at `0` unless you have a reason to change it

The `.env` file is gitignored and lives only on the Pi. Never commit it.

### Step 3 — Build the image

```bash
docker compose build
```

This is an arm64 build targeting the Pi 5. The TensorFlow wheel is big and slow to download and compile — the first build takes 10 to 20 minutes. Subsequent builds are much faster because Docker caches the builder layer. See [Tips](08-tips-and-future-work.md) for ways to speed it up (pre-pull the wheel, build on a faster machine and export, etc.).

Success looks like the build printing:

```
donkeycar 5.2.0 ✓
OakDWithImu, GpsImuFusedOakd importable ✓
```

If that line doesn't appear, the patch or custom-parts layer failed silently — check the COPY lines in the Dockerfile against your repo structure.

### Step 4 — Run a profile

```bash
docker compose --profile <profile> up
```

---

## Profiles

| Profile | Service | What it runs | Hardware used |
|---|---|---|---|
| `dl` | `car-deeplearning` | CNN pilot, camera only | OAK-D, VESC, F710 |
| `stock` | `car-pathfollowing` | Path-follow, unfused NMEA GPS (works with either receiver's plain NMEA output) | GPS, VESC, F710 |
| `fused` | `car-pathfollowing-fused` | Path-follow + GPS/IMU Kalman fusion | OAK-D (BNO086 IMU), SkyTraq GPS, VESC, F710 |
| `dl-fused` | `car-deeplearning-fused` | CNN drives + fusion telemetry logging | OAK-D, SkyTraq GPS, VESC, F710 |
| `dev` | `dev` | Interactive shell, source bind-mounted | All devices |

The `fused` profile is the team's main contribution — it's where `GpsImuFusedOakd` runs. The `stock` profile is useful if you want to test the GPS path without the fusion layer, or if you're running the original Point One Nav receiver (see [Path Following](05-path-following.md)).

For the dev shell (useful for testing imports or running quick scripts):

```bash
docker compose --profile dev run --rm dev
```

This drops you into bash inside the container with all four car-mode directories and `src/parts/` bind-mounted, so edits on the host show up immediately without a rebuild.

---

## Device mapping

Compose maps the host's `/dev/donkey-*` symlinks to fixed paths inside containers so the car configs don't need to care about the host's actual device names:

| Host symlink | Container path | Device |
|---|---|---|
| `/dev/donkey-gps` | `/dev/ttyUSB0` | SkyTraq PX1172RH GPS (CP2102, 115200 baud) |
| `/dev/donkey-vesc` | `/dev/ttyACM0` | VESC motor controller (115200 baud) |
| `/dev/bus/usb` | `/dev/bus/usb` | OAK-D (needs the full USB bus for hot-reset) |
| `/dev/input/js0` | `/dev/input/js0` | Logitech F710 gamepad |

The `device_cgroup_rules: ['c 189:* rmw']` entry lets the container keep talking to the OAK-D if it re-enumerates on the USB bus. Without it, the OAK-D goes silent after a reset and you have to restart the container.

---

## Data and model volumes

Each car-mode service bind-mounts its `data/` directory so recorded tubs land on the host, not inside the container (which would vanish on `docker compose down`). The model directories for the two deep-learning modes are mounted read-only — put your trained `.h5` file there before running.

```
./src/configurations/deeplearning/data    → /opt/car/deeplearning/data
./src/configurations/deeplearning/models  → /opt/car/deeplearning/models  (ro)
./src/configurations/pathfollowing/data   → /opt/car/pathfollowing/data
./src/configurations/pathfollowing_fused/data → /opt/car/pathfollowing_fused/data
```

---

## Smoke test (no hardware needed)

You can check that the image built correctly without plugging in any hardware:

```bash
docker compose --profile dev run --rm dev \
  python -c "import donkeycar; from donkeycar.parts.gps_imu_fused_oakd import GpsImuFusedOakd; print('ok')"
```

If that prints `ok`, the patches and custom parts are in place.

---

## See also

- [Hardware and VESC](01-hardware-and-vesc.md) — physical wiring and device paths
- [Pi and Software Setup](02-pi-and-software-setup.md) — host-native (non-Docker) path
- [Tips and Future Work](08-tips-and-future-work.md) — build speed, OAK-D ownership, GPS fix time, and what we'd improve next
