# Deep Learning (Camera) Mode

This doc covers the camera-pilot workflow: record driving data with the F710, train a CNN off the Pi, copy the model back, and run autopilot.

## How it works

The camera mode ignores GPS entirely. You drive the track manually while DonkeyCar saves OAK-D frames and your steering/throttle inputs to a tub. A small CNN (the `linear` model type) learns to map image → steering/throttle. At inference time the Pi runs the model and drives the car.

There are two configs under `src/configurations/`: `deeplearning` (OAK-D RGB only) and `deeplearning_fused` (same camera, plus GPS/IMU fusion telemetry). The recording and training steps are identical for both.

## Step 1 — Record on the car

SSH into the Pi, activate the venv, and launch the drive script:

```bash
source ~/env/bin/activate
cd ~/projects/WI26_DSC190_donkeycar/src/configurations/deeplearning
python manage.py drive --js
```

The `--js` flag enables the Logitech F710 at `/dev/input/js0`. RECOMMENDED TRAINING SESSION IS ~20 MINIMUM LAPS TO ACHIEVE 20,000 TRAINING IMAGES OF THE TRACK. You'll see the record count increment in the terminal. The tub lands in `data/` under this config directory.

Name your tubs something sortable i.e. `data/2026-02-04` — so you don't end up with a pile of anonymous runs when it's time to train.

The OAK-D captures RGB frames. Expected frame rate is roughly 15–20 fps. We modified the resolution fot he camera from standard 1080p in order to reduce the quantity of training data collected and optimize our training for the given tracl.

## Step 2 — Train off the car

You can train data directly on the Raspberry Pi but it might take a while. Follow these instructions to quickly train using the UCSD DSMLP computing cluster: 

```bash
donkey train --tub data --model models/mypilot.h5
```

Default model type is `linear`. Watch the validation loss — it should trend down over 10–20 epochs for a typical dataset. When it flattens out, you're done.

To transfer the tub:

```bash
# from your laptop
scp -r pi@<pi-ip>:~/projects/WI26_DSC190_donkeycar/src/configurations/deeplearning/data/. ./data/
```

Copy the finished model back:

```bash
scp models/mypilot.h5 pi@<pi-ip>:~/projects/WI26_DSC190_donkeycar/src/configurations/deeplearning/models/
```

## Step 3 — Run autopilot on the car

Back on the Pi:

```bash
cd ~/projects/WI26_DSC190_donkeycar/src/configurations/deeplearning
python manage.py drive --model models/mypilot.h5 --js
```

Switch the drive mode to local (full autopilot) via the web UI or the gamepad. The car will start steering on its own. If `pilot/angle` in the web UI telemetry shows `None`, the model didn't load — check the path.

## Verifying a recording

After recording, `data/<tub>/` should contain:
- `manifest.json`
- one or more `catalog_*.catalog` files
- 160x120 JPEG frames

If the tub directory is empty or missing `manifest.json`, the OAK-D probably wasn't detected. Run `python -c "import depthai; print(depthai.Device.getAllAvailableDevices())"` — if nothing comes back, re-seat the USB3 cable and try again.