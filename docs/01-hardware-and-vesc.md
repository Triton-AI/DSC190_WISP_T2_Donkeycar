# Hardware & VESC Setup

This is the hardware reference for the WI26 Team 2 (AKS) DonkeyCar. It covers what's on the car, where each device shows up in Linux, how power works, and how to configure the VESC motor controller. When another doc needs a port or baud rate, it points here.

---

## Car spec sheet

The car is a 1/10-scale RC chassis running DonkeyCar 5.2.0 on a Raspberry Pi 5.

| Subsystem | Part | Details |
|---|---|---|
| Compute | Raspberry Pi 5, 8 GB RAM | Raspberry Pi OS Bookworm, 64-bit; Python 3.11 |
| Camera + IMU | Luxonis OAK-D Wide Pro | Onboard BNO086 IMU; depthai 2.30.0.0 |
| GPS | SkyTraq PX1172RH | Over a CP2102 USB-UART bridge |
| Motor controller | VESC | USB serial to the Pi |
| Gamepad | Logitech F710, 2.4 GHz wireless | DonkeyCar's built-in `LogitechJoystick` mapping |
| Power | 4S LiPo or modified 19 V bench adapter | Through a FlipSky anti-spark switch |

---

## Ports and devices

| Device | Node | Baud | Consumed by |
|---|---|---|---|
| GPS (SkyTraq PX1172RH) | `/dev/ttyUSB0` | 115200 | GPS / fused GPS part |
| VESC | `/dev/ttyACM0` | 115200 | VESC drivetrain part |
| F710 gamepad | `/dev/input/js0` | — | `LogitechJoystick` controller |
| OAK-D | USB3 via depthai | — | OAK-D camera/IMU part |

The GPS config uses a stable by-id path so a reboot can't shuffle the `ttyUSBn` number. To find your device's path, run:

```bash
ls /dev/serial/by-id/
```

You'll see a `CP2102` entry. Use that full path in `GPS_SERIAL` in your `myconfig.py`. The path in our config looks like:

```
/dev/serial/by-id/usb-Silicon_Labs_CP2102_USB_to_UART_Bridge_Controller_0001-if00-port0
```

### Verify everything is present

```bash
ls -l /dev/serial/by-id/          # GPS bridge — expect a CP2102 entry
ls -l /dev/ttyACM* /dev/ttyUSB*   # VESC at ACM0, GPS at USB0
ls -l /dev/input/js0              # gamepad
python3 -c "import depthai; print(depthai.Device.getAllAvailableDevices())"
```

---

## GPS notes

The SkyTraq emits standard NMEA sentences (`$GNRMC`, `$GPGGA`, `$GNVTG`, `$PSTI`) at 115200 baud out of the box. DonkeyCar's GPS parser reads the RMC sentences; no patching needed.

One thing: you need a clear sky view to get a fix. Indoors the receiver reports NMEA status `V` (void) and the software correctly publishes nothing. Go outside, give it 30–60 seconds, and you'll see status `A`. See [GPS & Sensor Fusion](06-gps-and-sensor-fusion.md) for more.

**Note on the two GPS receivers:** This car currently ships the SkyTraq PX1172RH (CP2102, 115200 baud). The original course-standard receiver is the Point One Nav (Atlas), which uses a CP2105 dual-UART adapter at 460800 baud and a separate `p1_runner` process with Polaris/NTRIP RTK corrections. That setup is still fully documented — see [05 — Path Following](05-path-following.md) (Setup A), [06 — GPS and Sensor Fusion](06-gps-and-sensor-fusion.md), and the course docs under [`reference/`](reference/). If you find references to `CP2105`, `if01-port0`, `p1_runner`, Polaris, or 460800 baud, they describe the Point One Nav setup — check which receiver is actually on your car.

---

## OAK-D notes

The OAK-D Wide Pro has an onboard BNO086 IMU. In the fused configs we enable two IMU reports — `GAME_ROTATION_VECTOR` (orientation quaternion) and `LINEAR_ACCELERATION` (gravity-removed) — both at 50 Hz. The IMU is read out-of-band through depthai's `get_imu_data()`, not on the DonkeyCar memory bus, so the 50 Hz stream doesn't get downsampled to the 20 Hz vehicle loop.

One thing to be careful about: the OAK-D allows only one host connection at a time. In the fused config, the fusion part opens the device. Don't add the camera as a second vehicle part — opening it twice causes `X_LINK_ERROR` and USB contention that will also kill the gamepad. See [GPS & Sensor Fusion](06-gps-and-sensor-fusion.md) for details on how the fusion part works.

---

## Power system

Normal driving uses a 4S LiPo. For bench work you can use a modified 19 V laptop adapter stepped down through two Matek UBEC Duo regulators (input range 7–28 V) — handy for long stationary sessions.

The main power path runs through a FlipSky anti-spark switch. The switch failed on us once: the car went completely dark and the switch wasn't lit. If the car won't power on, check the switch before assuming it's the battery or Pi. We replaced ours; a spare is a good idea.

One more thing if you're measuring the bench supply: keep the multimeter red lead in the voltage jack, not the 10 A current jack. Probing voltage through the current jack is a dead short and will blow the fuse. We learned this the hard way.

---

## VESC setup

The VESC is the motor controller. It handles both throttle (brushless motor) and steering (servo). DonkeyCar talks to it over USB serial; the VESC itself is configured once using VESC Tool (the official desktop app), and after that the Pi just sends serial commands.

### How DonkeyCar uses the VESC

In every config, `DRIVE_TRAIN_TYPE = "VESC"`. DonkeyCar adds a `VESC` part to the vehicle loop that takes `steering` and `throttle` from the bus and calls `run(angle, throttle)` on the motor controller. It's a pure actuator — no outputs back onto the bus.

### myconfig.py values

These come from the running `pathfollowing_fused` config:

```python
DRIVE_TRAIN_TYPE        = "VESC"
VESC_SERIAL_PORT        = "/dev/ttyACM0"
VESC_BAUDRATE           = 115200
VESC_MAX_SPEED_PERCENT  = 0.25          # env-overridable via VESC_MAX_SPEED_PERCENT
VESC_STEERING_SCALE     = 0.5           # maps joystick [-1,1] → VESC [0,1]
VESC_STEERING_OFFSET    = 0.50
VESC_HAS_SENSOR         = True          # sensored (hall effect) BLDC motor
VESC_START_HEARTBEAT    = True          # keep-alive thread; the ESC times out without it
VESC_TIMEOUT            = 0.05
```

The steering math: the VESC servo input expects 0 to 1, but the joystick produces -1 to 1. `SCALE=0.5` and `OFFSET=0.5` remap that range correctly (centre = 0.5). If steering is reversed, negate the scale. If the car pulls to one side at rest, nudge the offset.

### One-time VESC Tool configuration

Do this with the car on a stand, wheels off the ground.

1. Connect the VESC to a laptop via USB and open VESC Tool.
2. Run Motor Setup → FOC detection for the sensored BLDC motor (this measures R/L/flux linkage + hall sensor timing).
3. Under App Settings, set the app mode to UART, baud 115200, and enable servo output for steering.
4. Write the config to the VESC.
5. Reconnect the VESC to the Pi and confirm it appears at `/dev/ttyACM0`.

For a deeper VESC Tool walkthrough with screenshots, see the official VESC Tool documentation at vesc-project.com and the UCSD ECE/MAE 148 VESC setup guide. Keep V6.x firmware; don't downgrade.

### Verify the VESC is working

```bash
ls -l /dev/ttyACM0
```

Then, with the car on a stand, start any config and apply a small amount of throttle on the F710. The wheels should spin and the servo should steer. If you get a permission error on the port:

```bash
sudo chmod a+rw /dev/ttyACM0
```

For a permanent fix, `sudo ./setup-host.sh` creates the udev rules that handle this automatically (see [Docker](07-docker.md) for the full setup-host runbook).

### VESC troubleshooting

| Symptom | Likely cause | Fix |
|---|---|---|
| `/dev/ttyACM0` missing | VESC not powered or not enumerated | Re-seat USB; check power; `dmesg \| tail` |
| Permission denied | udev/group not set | `sudo chmod a+rw /dev/ttyACM0` or run setup-host.sh |
| Steering reversed | Scale sign wrong | Negate `VESC_STEERING_SCALE` |
| Car drifts at centre | Offset off | Adjust `VESC_STEERING_OFFSET` |
| Motor cuts out after ~1 s | Heartbeat disabled | Set `VESC_START_HEARTBEAT = True` |

---

## See also

- [Pi & Software Setup](02-pi-and-software-setup.md) — SSH access, venv activation, software install
- [GPS & Sensor Fusion](06-gps-and-sensor-fusion.md) — how the SkyTraq + OAK-D IMU fusion works
- [Docker](07-docker.md) — setup-host.sh, udev symlinks, and the full Docker runbook
