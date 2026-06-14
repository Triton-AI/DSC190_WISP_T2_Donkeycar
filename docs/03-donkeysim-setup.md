# DonkeySim Setup

The DonkeyCar simulator (DonkeySim) lets you practice the full record-train-drive loop without touching the car. You get a Unity-based track, a virtual camera feed, and the same DonkeyCar web UI you'd use on the real hardware. This doc covers getting it running on a Mac (Apple Silicon) or a Windows machine, then walks through collecting a tub and training a model.

One thing to set expectations on: the sim only exercises the vision/deep-learning path. There's no NMEA source in the sim, so the GPS path-following configs (`pathfollowing`, `pathfollowing_fused`) can't be tested here. Use the sim for `deeplearning` work; bring the real car out for GPS. See [GPS and Sensor Fusion](06-gps-and-sensor-fusion.md) for that side of things.

---

## A. Mac host (Apple Silicon)

Intel Macs should follow the same steps but use the x86_64 sim binary instead of the macOS arm64 build; some conda package versions may differ.

### Prerequisites

- Miniforge or Miniconda installed.
- The macOS DonkeySim app build — download it from the [gym-donkeycar releases page](https://github.com/tawnkramer/gym-donkeycar/releases). Grab the latest macOS build (look for `DonkeySimMac` in the assets).
- Gatekeeper will likely block it the first time. Go to System Settings > Privacy & Security and allow it to run.

### Set up the environment

```bash
conda create -n donkey python=3.11 -y
conda activate donkey
pip install donkeycar
pip install gym-donkeycar
```

### Create a car project

```bash
donkey createcar --path ~/mysim
```

### Configure myconfig.py

Open `~/mysim/myconfig.py` and set these keys:

```python
DONKEY_GYM = True
DONKEY_SIM_PATH = "/path/to/DonkeySimMac/donkey_sim.app"
# If you'd rather launch the app yourself first, use "remote" instead:
# DONKEY_SIM_PATH = "remote"
DONKEY_GYM_ENV_NAME = "donkey-generated-track-v0"
SIM_HOST = "127.0.0.1"
DRIVE_TRAIN_TYPE = "MOCK"
CAMERA_TYPE = "MOCK"
```

`MOCK` tells DonkeyCar to skip the real camera and motor parts — the simulator provides both.

### Drive

```bash
cd ~/mysim
python manage.py drive
```

The sim app should open and show the track. Open `http://localhost:8887` in a browser to get the drive UI. If the app doesn't open automatically, launch it manually first and use `DONKEY_SIM_PATH = "remote"`.

The sim communicates over port 9091 by default. If you see a connection error, make sure the sim window is up before you run `manage.py`.

---

## B. Windows host

Windows doesn't have a native DonkeyCar environment, so you have two options: an Ubuntu VM or WSL2. The VM is more straightforward for display; WSL2 is lighter but takes a bit more work to get the sim window rendering.

### Option 1: Ubuntu VM (VirtualBox or VMware)

Before you start: make sure virtualization is enabled in your BIOS/UEFI (usually listed as Intel VT-x or AMD-V). VirtualBox won't run a 64-bit guest without it.

Create the VM:

- Download [Ubuntu 22.04 LTS (x86_64)](https://ubuntu.com/download/desktop).
- In VirtualBox (or VMware): create a new VM, give it at least 4 GB RAM, 2 CPUs, and 20 GB disk.
- Enable 3D acceleration in the display settings if available — the sim window runs better with it.

Inside the VM, update and install dependencies:

```bash
sudo apt update && sudo apt upgrade -y
sudo apt install -y git python3-venv python3-pip
```

Install Miniforge, then create the env:

```bash
# download and run the Miniforge installer for Linux x86_64
# then:
conda create -n donkey python=3.11 -y
conda activate donkey
pip install donkeycar
pip install gym-donkeycar
```

Get the Linux sim binary:

Download `DonkeySimLinux` from the [gym-donkeycar releases page](https://github.com/tawnkramer/gym-donkeycar/releases). Make the binary executable:

```bash
chmod +x DonkeySimLinux/donkey_sim.x86_64
```

Create a car project and configure myconfig.py:

```bash
donkey createcar --path ~/mysim
```

```python
DONKEY_GYM = True
DONKEY_SIM_PATH = "/home/<your-user>/DonkeySimLinux/donkey_sim.x86_64"
DONKEY_GYM_ENV_NAME = "donkey-generated-track-v0"
SIM_HOST = "127.0.0.1"
DRIVE_TRAIN_TYPE = "MOCK"
CAMERA_TYPE = "MOCK"
```

If the sim window doesn't open from inside `manage.py`, launch the binary manually first and set `DONKEY_SIM_PATH = "remote"`.

### Option 2: WSL2

Enable WSL2 in Windows Features (or run `wsl --install` from an admin PowerShell). Install Ubuntu 22.04 from the Microsoft Store. You'll need [WSLg](https://github.com/microsoft/wslg) (included in Windows 11, available for Windows 10 with a recent update) to get the sim window to render. Without WSLg, use the "remote" sim path trick: launch the Windows sim binary natively, set `SIM_HOST` to point at it, and run `manage.py` from inside WSL2.

From inside the WSL2 Ubuntu shell, the setup steps are the same as the VM steps above — Linux sim binary, same pip installs, same myconfig.py keys.

---

## Shared: record a tub and train a model

Once `manage.py drive` is running and the sim window is open, the rest of the workflow is the same regardless of platform.

### Record

Drive several laps using the web UI at `http://localhost:8887`. Use a joystick or the on-screen controls. DonkeyCar writes each frame to `~/mysim/data/`. A few hundred records is enough to test the pipeline; a few thousand gives a better model. Hit Record in the UI, drive your laps, then stop recording.

### Train

```bash
cd ~/mysim
donkey train --tub data --model models/mypilot.h5
```

The default model type is `linear`. Training usually converges in 10–20 epochs for a small dataset. Watch the validation loss — if it stops dropping, you're done.

### Run autopilot

```bash
python manage.py drive --model models/mypilot.h5
```

In the web UI, switch the drive mode to Local (full autopilot). The car should drive itself around the track. If it immediately veers off, you probably need more or cleaner training data.

One thing worth knowing before you get excited: a model trained on sim images won't transfer directly to the real track. The synthetic textures are different enough that real-world inference needs real-world data. The sim is still worth doing — you'll have run the full pipeline, tub format, training loop, model inference, drive-mode switching — but plan on collecting real data before you put the car on the outdoor track.

---

## See also

- [Deep Learning](04-deep-learning.md) — same record-train-drive loop on the real car
- [Hardware and VESC](01-hardware-and-vesc.md) — what you're eventually driving
- [GPS and Sensor Fusion](06-gps-and-sensor-fusion.md) — the path-following side that the sim can't exercise
