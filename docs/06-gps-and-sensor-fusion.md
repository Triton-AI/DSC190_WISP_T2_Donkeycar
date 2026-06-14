# GPS & Sensor Fusion

This doc covers the two GPS receivers this platform supports, why the SkyTraq variant needs IMU
fusion, and how that fusion is implemented. If you're setting up path-following, read this before
touching any GPS config.

---

## Two supported receivers

This platform has been run with two GPS receivers. Which one is on your car determines how you
bring up GPS. Check before you do anything else:

```bash
ls /dev/serial/by-id/
```

A `CP2105` entry means you have the **Point One Nav (Atlas)** — the original course-standard
receiver. A `CP2102` entry means you have the **SkyTraq PX1172RH** — the low-cost alternative
this team built the fusion layer around.

### Point One Nav (Atlas)

The Point One Nav is the receiver ECE/MAE 148 recommends. It has an onboard IMU and supports
RTK cm-accuracy corrections through Polaris/NTRIP.

- USB bridge: CP2105 dual-UART; NMEA comes out on the `if01` interface.
- Baud rate: 460800.
- Requires a separate `p1_runner` process running alongside `manage.py` to relay Polaris/NTRIP
  RTK corrections — two terminals, Polaris credentials in a `.env` file.
- `GPS_SERIAL` in `myconfig.py` points to `…CP2105…-if01-port0`.

The full Point One setup procedure is in [Path Following](05-path-following.md) (Setup A), with
the original course reference docs at
[`reference/ece-mae-148-ta-documentation.md`](reference/ece-mae-148-ta-documentation.md) and
[`reference/ucsd-robocar-guide.md`](reference/ucsd-robocar-guide.md).

To install the `p1_runner` tooling (the Docker image already has this; for host-native runs):

```bash
git clone https://github.com/UCSD-ECEMAE-148/quectel ~/projects/quectel
cd ~/projects/quectel/p1_runner
pip install -r requirements.txt && pip install .
```

It's a two-terminal run: `p1_runner` relays Polaris/NTRIP RTK corrections to the receiver on
the `if00` UART while `manage.py` reads NMEA on `if01`. Ask your TA for Polaris credentials.

### SkyTraq PX1172RH

The SkyTraq is the receiver on this car. It costs a fraction of the price, runs off a single USB
port, and streams NMEA fixes with no external services.

- USB bridge: CP2102 (single UART) on `/dev/ttyUSB0`.
- Baud: 115200.
- Sentences: `$GNRMC`, `$GPGGA`, `$GNVTG`, `$PSTI,…` — NMEA out of the box.
- No RTK relay needed. The PX1172RH is RTK-capable if you feed it RTCM, but it streams
  standalone fixes without corrections.
- One terminal. `manage.py` reads the port directly.

Set `GPS_SERIAL` in `myconfig.py` to the full path from the `by-id/` listing — don't hardcode
`/dev/ttyUSB0` directly, since that symlink can shift when other USB devices are attached. The
by-id path is stable.

### Side by side

| | Point One Nav | SkyTraq PX1172RH |
|---|---|---|
| USB bridge | CP2105 dual-UART | CP2102 single UART |
| Baud | 460800 | 115200 |
| RTK corrections | `p1_runner` + Polaris/NTRIP | none required |
| Terminals to launch | two | one |
| Onboard IMU | yes | no → motivates OAK-D BNO086 fusion (below) |
| `GPS_SERIAL` format | `…CP2105…-if01-port0` | `…CP2102…-if00-port0` |

---

## The tradeoff: SkyTraq has no onboard IMU

The Point One Nav has an onboard IMU. The SkyTraq doesn't — that's the cost of the cheaper
receiver. It also only outputs position updates at around 10 Hz. For a moving car running
path-following, that's rough: the map dot skips, heading estimates lag, and the controller has
nothing useful between GPS pulses.

The solution was to fuse the SkyTraq with the IMU already on the car: the BNO086 built into the
OAK-D Wide Pro camera. That fusion is the main technical contribution of this project. If you're
running a Point One Nav, the receiver's onboard IMU handles this and you don't need the fusion
layer.

---

## How the fusion works: GpsImuFusedOakd

The custom part lives at `gps_imu_fused_oakd.py`. In the `pathfollowing_fused` and
`deeplearning_fused` modes, it replaces the stock GPS-only chain entirely.

**IMU at 50 Hz.** The BNO086 reports GAME_ROTATION_VECTOR (quaternion for heading) and
LINEAR_ACCELERATION (gravity-removed body-frame accelerations). The part reads these by calling
`oak_d.get_imu_data()` directly — not through the DonkeyCar vehicle bus. This is intentional:
the bus runs at ~20 Hz and would downsample the 50 Hz IMU stream. Reading out-of-band lets the
fusion loop run its full predict step at 50 Hz.

**GPS at ~10 Hz.** A second thread reads `$GNRMC` / `$GPRMC` sentences from the serial port
and parses them with `pynmea2`. Each new fix updates the Kalman filter's position estimate and,
above 0.8 m/s, blends GPS course into the heading state.

**5-state Kalman filter.** State is `[x, y, vx, vy, yaw]` in a local ENU frame anchored to
UTM. The predict step uses IMU acceleration rotated into world frame. The correction steps come
from GPS position and IMU yaw. GPS position noise is set at 1.5 m (`SIGMA_GPS_M`); IMU yaw
noise at 2 degrees (`SIGMA_YAW_RAD`). These values came from the ECE148 Team 12 implementation
we adapted and haven't been retuned for this car — see [Tips & Future Work](08-tips-and-future-work.md)
if you want to dial them in.

**Origin-relative output.** The part publishes `pos/x` and `pos/y` in metres relative to the
UTM origin it captured at startup (after a 3-second stabilization window once the first fix
arrives). The downstream path-follow chain — `OriginOffset`, `CsvThrottlePath`, `CTE`,
`PlotCircle` — sees small metre-scale coordinates and works unchanged. The B button on the F710
resets the user-facing origin through the stock `OriginOffset` part; the fusion part's internal
UTM anchor stays fixed.

**Startup timing.** On launch, `pos/x` and `pos/y` are `None` until the GPS has a fix and 3
seconds pass. Go outside and wait for the map dot to appear before pressing record or starting a
follow run. See [Tips & Future Work](08-tips-and-future-work.md) for more on getting a clean
first fix.

---

## The one rule: the fusion part owns the OAK-D

The OAK-D allows exactly one host connection. `GpsImuFusedOakd` opens that connection and holds
it for the session. If `manage.py` also adds the camera as a separate vehicle part, two threads
try to poll the same depthai device at the same time. You'll get a `RuntimeError: … X_LINK_ERROR`
from depthai, and — this one took us a while to track down — the USB contention also starves
`/dev/input/js0`, so the F710 gamepad goes completely unresponsive. Both failures happen
simultaneously and look like unrelated crashes.

The correct wiring: construct `OakDWithImu`, add it to the vehicle (for the camera outputs),
then pass the same instance into `GpsImuFusedOakd`. Add only the fusion part for GPS/IMU — do
not add a second camera part. The `pathfollowing_fused/manage.py` already does this correctly;
just don't copy patterns from the non-fused configs when modifying it.

Full details and the Docker equivalent are in [Tips & Future Work](08-tips-and-future-work.md).

---

## Configuring GPS in myconfig.py

Two settings in `myconfig.py` control the GPS:

```python
GPS_SERIAL = "/dev/serial/by-id/usb-Silicon_Labs_CP2102_USB_to_UART_Bridge_Controller_<your-serial>-if00-port0"
GPS_SERIAL_BAUDRATE = 115200
```

Find your device's exact path:

```bash
ls /dev/serial/by-id/
```

Copy the `CP2102` entry verbatim. Baud is 115200. Don't change it.

To watch the fusion output in real time, set `GPS_DEBUG = True` in `myconfig.py` before
launching. You'll see lines like:

```
[fusion-oakd] pos=(1.23,0.87) vx=0.41 vy=0.12 yaw=14.3deg spd=0.43 gps_seq=47 gps_age=0.09s acc=0.21
```

`gps_seq` incrementing means the GPS thread is receiving fixes. `gps_age` under ~0.2 s means
corrections are landing in time. If `pos=(None,None)` persists more than ~30 seconds outdoors,
see [Tips & Future Work](08-tips-and-future-work.md).

---

## Where the code lives (host-native vs Docker)

The source is in `src/parts/gps_imu_fused_oakd.py` and `src/parts/oak_d_with_imu.py` in this
repo. But when you run host-native (`python manage.py drive`), DonkeyCar imports parts from the
installed location:

```
~/env/lib/python3.11/site-packages/donkeycar/parts/
```

Editing `src/parts/` alone does nothing when running host-native. You need to copy your changes
into the site-packages path, or reinstall the package. `src/parts/` and `src/patches/` only
feed the Docker image build. This trips up everyone at least once — see [Docker](07-docker.md)
for the full workflow.

---

## See also

- [Path Following](05-path-following.md) — both GPS setups for path following; Point One setup
  steps are in Setup A
- [Docker](07-docker.md) — how the Docker image bundles these parts; fused mode profile
- [Tips & Future Work](08-tips-and-future-work.md) — GPS fix troubleshooting, OAK-D ownership
  gotcha, Kalman tuning ideas
- [ECE/MAE 148 TA Documentation](reference/ece-mae-148-ta-documentation.md) — original course
  GPS setup for Point One Nav
- [UCSD Robocar Guide](reference/ucsd-robocar-guide.md) — original course Point One Nav
  connection guide
