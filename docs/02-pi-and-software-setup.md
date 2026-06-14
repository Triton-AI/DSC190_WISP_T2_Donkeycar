# Raspberry Pi & Software Setup

This doc covers getting onto the Pi, activating the right Python environment, and understanding how the repo and the DonkeyCar vehicle loop are structured. Read it once before you touch anything — the site-packages footgun near the end has bitten people.

---

## Connecting to the Pi

The Pi runs Raspberry Pi OS Bookworm (64-bit) and should be reachable by mDNS hostname on the lab network:

```bash
ssh pi@donkeycar.local
```

If mDNS isn't resolving, find the Pi's IP address on the router or via `arp -a`, then `ssh pi@<pi-ip>`. Both should work the same.

## Activating the environment

All car software runs inside a virtualenv at `~/env`. Activate it every session:

```bash
source ~/env/bin/activate
```

Quick sanity check:

```bash
python --version    # Python 3.11.x
donkey --version    # 5.2.0
```

If `donkey: command not found`, the venv isn't active. That's the most common first-session stumble.

## Verify hardware is present

Before running any mode, confirm the expected devices are visible:

```bash
ls -l /dev/ttyACM0 /dev/ttyUSB0 /dev/input/js0
```

In order: VESC, GPS, and the F710 gamepad. For the OAK-D camera:

```bash
python3 -c "import depthai; print(depthai.Device.getAllAvailableDevices())"
```

If a device is missing, check USB seating and power. The OAK-D in particular needs a solid USB 3 connection. Serial permission errors (`Permission denied`) are usually fixed with:

```bash
sudo chmod a+rw /dev/ttyACM0   # or /dev/ttyUSB0
```

See [Hardware & VESC](01-hardware-and-vesc.md) for the full port/baud table.

---

## Repo layout

The repo clones to `~/projects/WI26_DSC190_donkeycar/` (or wherever you put it). The part that matters day-to-day:

```
src/
  configurations/
    deeplearning/            vision-only deep learning
    deeplearning_fused/      deep learning + GPS/IMU fusion
    pathfollowing/           GPS path following, no IMU
    pathfollowing_fused/     GPS + IMU fused  (primary mode)
  parts/                     custom parts — Docker build only
  patches/                   stock-file patches — Docker build only
```

Each configuration directory is self-contained with its own `manage.py`, `config.py`, and `myconfig.py`. To run a mode:

```bash
cd ~/projects/WI26_DSC190_donkeycar/src/configurations/pathfollowing_fused
python manage.py drive
```

Then open the web UI at `http://donkeycar.local:8887`.

---

## The site-packages footgun

This is the thing most likely to cost you an hour if you don't know it.

When you run `python manage.py drive` directly on the Pi, DonkeyCar imports its parts from the installed package — not from the repo:

```
~/env/lib/python3.11/site-packages/donkeycar/parts/
```

`src/parts/` and `src/patches/` in the repo exist only to feed the Docker image at build time. Editing them does absolutely nothing to a host-native run. If you change `GpsImuFusedOakd` in `src/parts/gps_imu_fused_oakd.py` and wonder why nothing changed on the car — that's why.

**To change a part for a host-native run:** edit the site-packages copy directly. If you also want Docker to pick it up, mirror the change into `src/parts/` afterward.

The files that differ from a stock DonkeyCar 5.2.0 pip install are: modified `path.py`, `oak_d.py`, and `tub_v2.py`; added `gps_imu_fused_oakd.py` and `oak_d_with_imu.py`. Everything else is byte-for-byte upstream. You can verify against the hash manifest at `~/env/lib/python3.11/site-packages/donkeycar-5.2.0.dist-info/RECORD`.

---

## How the vehicle loop works

DonkeyCar runs a `Vehicle` that holds an ordered list of parts. On each tick (20 Hz by default):

1. Each part's `run()` or `run_threaded()` is called in registration order.
2. A part reads named inputs from a shared memory dict, does its thing, and writes named outputs back.
3. Parts registered with `threaded=True` also get a persistent background `update()` thread that runs independently between ticks.

The data flow for path following with fusion looks roughly like this:

```
[GPS/IMU part] → pos/x, pos/y → [OriginOffset] → [CsvThrottlePath] → [CTE] → [PID_Pilot]
                                  [controller]  → user/steering, user/throttle
                                                          ↓
                                               [DriveMode] → steering, throttle → [VESC]
```

`GpsImuFusedOakd` reads the OAK-D's onboard BNO086 IMU at 50 Hz through a depthai pipeline running out-of-band — it doesn't use the DonkeyCar bus for that. The Kalman filter runs inside the part and publishes origin-relative `pos/x` and `pos/y` in metres. The rest of the path-follow chain doesn't know or care that fusion happened.

Watch out: any part registered with `outputs=[]` must return `None` — not `(None, None)`, not an empty tuple. The loop only stores a part's return value when it's not `None`, and a tuple gets stored, which crashes with `IndexError: list index out of range`. Easy to hit when adding a new part.

---

## See also

- [GPS & Sensor Fusion](06-gps-and-sensor-fusion.md) — how `GpsImuFusedOakd` works in detail
- [Docker](07-docker.md) — if you want containerized runs instead of host-native
- [Tips & Future Work](08-tips-and-future-work.md) — practical gotchas and things we'd do differently
