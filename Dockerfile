# syntax=docker/dockerfile:1.6
# ============================================================================
# WI26 DonkeyCar — multi-stage arm64 image for Raspberry Pi 5 / Bookworm host.
#
# Stages:
#   base    — system deps shared by every later stage
#   builder — heavy pip wheels (donkeycar, depthai, tensorflow-aarch64)
#   runtime — slim app-only image; what the car services run
#   dev     — runtime + iteration tools (ipython, ipdb, pytest)
#
# Build (arm64):
#   docker buildx build --platform linux/arm64 --target runtime -t wi26-donkeycar:latest .
# Run:
#   docker compose --profile fused up
# ============================================================================

# ---- Stage 1: base ---------------------------------------------------------
FROM arm64v8/python:3.11-bookworm AS base

ENV DEBIAN_FRONTEND=noninteractive \
    PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1

RUN apt-get update && apt-get install -y --no-install-recommends \
      libhdf5-dev libusb-1.0-0 libgl1 libglib2.0-0 \
      i2c-tools joystick udev curl ca-certificates git \
 && rm -rf /var/lib/apt/lists/*


# ---- Stage 2: builder ------------------------------------------------------
FROM base AS builder
WORKDIR /build

# Pin every heavy dep. Versions match what's currently in ~/env, verified working.
RUN pip install --prefix=/install \
      "donkeycar[pi]==5.2.0" \
      "depthai==2.30.0.0" \
      "tensorflow-aarch64==2.15.1" \
      "pyubx2==1.3.0" \
      "pynmea2==1.18.0" \
      "utm==0.8.1" \
      "pyserial==3.5"

# Quectel / Point One p1_runner — UCSD's fork. Pulls in fusion-engine-client
# and ntripstreams (PointOneNav forks pinned to specific commits) via
# requirements.txt, plus construct, gpstime, websockets, urllib3, psutil.
RUN git clone --depth=1 https://github.com/UCSD-ECEMAE-148/quectel /opt/quectel \
 && pip install --prefix=/install -r /opt/quectel/p1_runner/requirements.txt \
 && pip install --prefix=/install /opt/quectel/p1_runner


# ---- Stage 3: runtime ------------------------------------------------------
FROM base AS runtime

# Copy pip-installed packages from builder.
COPY --from=builder /install /usr/local

# Layer 1: apply UCSD upstream patches over donkeycar's pip-installed files.
# These overwrite the stock oak_d.py (split rgb/depth queues) and tub_v2.py
# (extension= kwarg fix) per ECE/MAE 148 doc Steps 2-3.
COPY src/patches/donkeycar/ /usr/local/lib/python3.11/site-packages/donkeycar/

# Layer 2: drop in our additive custom parts (new files, not patches).
COPY src/parts/oak_d_with_imu.py     /usr/local/lib/python3.11/site-packages/donkeycar/parts/
COPY src/parts/gps_imu_fused_oakd.py /usr/local/lib/python3.11/site-packages/donkeycar/parts/
COPY src/parts/my_joystick.py        /usr/local/lib/python3.11/site-packages/donkeycar/parts/

# Layer 3: car directories and tools.
# Each car mode lives under src/configurations/<mode>/ in the repo.
COPY src/configurations/deeplearning/        /opt/car/deeplearning/
COPY src/configurations/deeplearning_fused/  /opt/car/deeplearning_fused/
COPY src/configurations/pathfollowing/       /opt/car/pathfollowing/
COPY src/configurations/pathfollowing_fused/ /opt/car/pathfollowing_fused/
COPY src/tools/                              /opt/tools/

RUN chmod +x /opt/tools/entrypoint.sh /opt/tools/*.py 2>/dev/null || true

# Sanity: confirm imports resolve to the patched + custom files.
RUN python -c "import donkeycar; \
               from donkeycar.parts.oak_d_with_imu import OakDWithImu; \
               from donkeycar.parts.gps_imu_fused_oakd import GpsImuFusedOakd; \
               print('donkeycar', donkeycar.__version__, '✓'); \
               print('OakDWithImu, GpsImuFusedOakd importable ✓')"

WORKDIR /opt/car
ENTRYPOINT ["/opt/tools/entrypoint.sh"]
CMD ["bash"]


# ---- Stage 4: dev ----------------------------------------------------------
FROM runtime AS dev
RUN pip install ipython ipdb pytest pylint
