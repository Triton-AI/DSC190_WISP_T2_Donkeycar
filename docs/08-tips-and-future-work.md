# Tips

Two halves here. Part 1 is the real-world gotchas we ran into — the kind of thing that costs you an afternoon if nobody warns you. Part 2 is what we'd tackle next if the project kept going.

---

## Setup

### OAKD Fusion bug

In fused mode (`pathfollowing_fused` or `deeplearning_fused`) the `GpsImuFusedOakd` part opens the camera over USB to read the BNO086 IMU. If you also add the standard DonkeyCar camera part pointing at the same device, you'll get an XLink/USB crash — and it takes the F710 gamepad down with it.
 Fix: in fused mode, ensure only the fusion part touches the OAK-D, a second camera part is likely to crash the runtime.


### Use original `pathfollowing` config if using the PointOneNav

Both GPS receivers are supported. If your car has the Point One Nav (you'll see a CP2105 dual-UART bridge under `ls /dev/serial/by-id/`), the original course path-following workflow is the right starting point. See [Path Following](05-path-following.md) Setup A for the step-by-step procedure, and the course TA docs in [`reference/ece-mae-148-ta-documentation.md`](reference/ece-mae-148-ta-documentation.md) for the original Point One Nav + DonkeyCar setup. The configs in this repo that apply to the SkyTraq (Setup B) are for the specific receiver we have on this car.


### Docker and library versioning

We built against depthai 2.30.0.0 and donkeycar 5.2.0. Both are version-sensitive — a minor bump on either side can break the IMU pipeline or the path-follow parts. If you're setting up fresh, use the Docker image (see [Docker](07-docker.md)) or install the exact pinned versions in the venv:

```bash
source ~/env/bin/activate
pip install donkeycar==5.2.0 depthai==2.30.0.0
```

### First docker build

Should take around 25 minutes. Subsequent builds will use the cache to build faster for future developments. Run `sudo ./setup-host.sh` before the first build; it creates the `/dev/donkey-*` udev symlinks the compose file expects.

### Docker build fails

Happens occasionally when retrieving dependencies for docker

```bash
docker compose build --no-cache
```


### VESC heartbeat bug

The VESC expects a heartbeat from the driver. If the DonkeyCar VESC part stops sending it (crash, bad config, part not loaded), the controller cuts motor output as a safety measure. Correct behavior, but confusing the first time the motor just stops mid-drive. Make sure `VESC_START_HEARTBEAT = True` in `myconfig.py` and that the VESC part is actually loading.

### F710 pairing

Ensure the controller's USB receiver before starting, power the gamepad on, and wait for the LED to stop blinking. If `manage.py` starts without a gamepad present, the joystick part may fail silently. The gamepad shows up at `/dev/input/js0` — confirm it's there before launching.

### Adapting src parts/patches

 When running host-native (`python manage.py drive` inside the venv), the four configs in `src/configurations/` import custom parts from the donkeycar install inside the venv:

```
~/env/lib/python3.11/site-packages/donkeycar/parts/
```

The `src/parts/` directory feeds the Docker image only. Editing files in `src/parts` has no effect on a host-native run. If you change a custom part and nothing happens, you're probably editing the wrong copy. The Docker image is built from `src/parts/` and `src/patches/`.

---

## Future work


### ROS 2 bridge

Exposing the car's I/O as ROS 2 topics is the logical next step. The idea: a single bridge part added to `manage.py` creates an `rclpy` node in a background thread, publishes sensor data (position, IMU, camera, mode) as standard ROS 2 messages, and listens for drive commands on `/ackermann_cmd` or `/cmd_vel`. That would let external ROS 2 nodes control the car without touching DonkeyCar internals — useful for connecting Nav2, writing a custom planner, or just recording a rosbag.

We built a standalone prototype that proves the topic contract works with dummy data. The main thing to get right is the Python environment: `rclpy` is a C extension that has to match the interpreter version, and DonkeyCar's venv runs Python 3.11. Two paths get you a 3.11-compatible ROS 2:

- **RoboStack** (what we planned on trying first): install ROS 2 Humble from the `robostack-humble` conda channel into a Python 3.11 conda env, then install DonkeyCar's deps (donkeycar, depthai 2.30.0.0, etc.) into that same env. RoboStack ships Humble built for Python 3.11, which matches the venv, so DonkeyCar and `rclpy` can live in one interpreter. Re-validate depthai and the VESC in that env before you rely on it.
- **Build ROS 2 from source on Bookworm**: it compiles against the system Python 3.11, so it's also 3.11-native. Takes 1–3 hours on the Pi; [this install script](https://github.com/ozandmrz/ros2_raspberry_pi_5) is a good starting point. Use this if RoboStack hits a snag.

The gate check before writing any bridge code:

```bash
python -c "import rclpy; print(rclpy.__file__); print('OK')"
```

That has to pass from the same interpreter that runs `manage.py`. Once it does, the bridge is one part added to `manage.py` that spins an `rclpy` node in a background thread. Build it in phases: validate the env, then publish read-only telemetry, then add the command subscriber last — so the car only accepts ROS 2 drive commands once everything else is proven on a stand.

The planned topic contract for the bridge:

| Topic | Type | Direction |
|---|---|---|
| `/dk/imu/data` | `sensor_msgs/Imu` | out |
| `/dk/gps/fix` | `sensor_msgs/NavSatFix` | out |
| `/dk/odom` | `nav_msgs/Odometry` | out |
| `/dk/camera/image_raw` | `sensor_msgs/Image` | out |
| `/dk/mode` | `std_msgs/String` | out |
| `/ackermann_cmd` | `ackermann_msgs/AckermannDriveStamped` | in |
| `/cmd_vel` | `geometry_msgs/Twist` | in |

