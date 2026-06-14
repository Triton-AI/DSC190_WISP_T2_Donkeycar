# GPS Path Following

This doc covers the path-following modes `pathfollowing_fused` (GPS + IMU, our primary config). This document covers general techniques for recording paths and driving the loop, performing autopilot, as well as PID tuning. The instructions are generally similar for both cars but have their differences. Here is the source for the original pathfollowing instructions: https://docs.google.com/document/d/1VeWe5lWh3oB3GlEVowoPrXruzKi2Am8tP-r6KEEmcX8/edit?tab=t.bvfiy84g2m2v#heading=h.9chd122sgnee

---

## How it works

The system records a waypoint every `PATH_MIN_DIST` metres (default .2m) and saves them as `donkey_path.csv` in meters relative to the origin as local coordinates. When you switch to autopilot the car computes distance from  the nearest path segment and feeds that error into a PID that steers it back. PID tuning handles both speed and steering.

| Config | Position source |
|---|---|
| `pathfollowing` | PointOneNav GPS (IMU onboard)|
| `pathfollowing_fused` | SkyTraqGPS + OAK-D BNO086 IMU using Kalman filters |
 isolate GPS behavior or rule out fusion issues.

---

---

## Recording a path

Navigate to the config directory:

```bash
cd ~/projects/WI26_DSC190_donkeycar/src/configurations/pathfollowing_fused
source ~/env/bin/activate
```

Start the car with GPS debug logging on:

```bash
GPS_DEBUG=True python manage.py drive
```

Watch the terminal. Wait for the line `UTM origin set …` — that's your signal that the GPS has a fix and has locked in an initial position. Until you see that line, nothing records.

Once you have a fix:

1. Place the car at your intended start/finish line.
2. Press **B** to reset the origin to this exact spot. The map and path coordinates will all be relative to here.
3. Press **L1** to start recording. The terminal logs `Setting Recording = True`.
4. Drive one complete loop, finishing back near the start.
5. Press **L1** again to stop recording.
6. Press **R1** to save. The terminal prints `That path was saved to donkey_path.csv`.

Verify the file looks reasonable:

```bash
head donkey_path.csv
```

You should see many rows of small `x, y, throttle` values in metres, not six-digit UTM coordinates.
You should also see output from the [OAKD-Fused] part relaying information about relative positioning, heading, and positional data (x,y,vx,vy,acc)

---

## F710 button map

| Button | Action |
|---|---|
| B | Reset origin to current position |
| L1 | Toggle recording on/off |
| R1 | Save path to `donkey_path.csv` |
| X | Load saved path |
| Y | Erase path from memory |
| Start | Toggle user / autopilot mode |
| A | Emergency stop |
| R2 / L2 | Increase / decrease PID P |
| D-pad right / left | Increase / decrease PID D |

One note about the d-pad: the F710 reports it as an axis, not discrete buttons, so DonkeyCar's normal button wiring doesn't reach it. The fused `manage.py` patches the d-pad handlers directly to make the live PID tuning work.

---

## Running autopilot

Return the car to your start line. The GPS fix only needs to be acquired once per session; you don't need to restart.

1. Press **B** to reset the origin back to the start line.
2. Press **X** to load the saved path. The terminal confirms the load.
3. Lift the car onto a stand for the first run — put it on the ground only once you've seen it steer the right direction.
4. Press **Start** to hand control to the autopilot. The car begins tracking the path.
5. Press **Start** again to take back control, or **A** for an immediate stop.

In autopilot the terminal shows `cte/error` and `pilot/steering` updating in real time. That's what to watch while tuning.

---

## PID tuning

The steering controller is a PID on cross-track error. Throttle is replayed from the recording, so the only thing to tune is steering.

Starting values from `myconfig.py`:

```python
PID_P = 0.053
PID_I = 0.0
PID_D = 0.055
PID_P_DELTA = 0.01
PID_D_DELTA = 0.01

PATH_SEARCH_LENGTH = 80
PATH_LOOK_AHEAD    = 25
PATH_LOOK_BEHIND   = 3
PATH_SCALE         = 5
```

These are the values we landed on. They're a reasonable starting point but you'll almost certainly want to adjust for different surfaces, loop sizes, and speeds.

P scales how hard the car steers in response to CTE. Too low and it drifts wide; too high and it weaves. Raise it until you see weave, then back off a little.

D damps that oscillation. Once P makes the car weave, D smooths it out. This one took us some iteration — adding D too fast makes the response sluggish rather than smooth.

Leave I at 0 unless there's a consistent offset in one direction across the whole lap. Even then, be careful; I accumulates and can cause slow-growing overcorrections on a loop.

Tune live with the gamepad while the car is running. R2 raises P; L2 lowers it. D-pad right raises D; left lowers it. Changes take effect immediately but are not saved automatically — write the values you like back into `myconfig.py` when you're done.

If the car steers the wrong way entirely (away from the path rather than toward it), flip the sign of `VESC_STEERING_SCALE` in `myconfig.py`.