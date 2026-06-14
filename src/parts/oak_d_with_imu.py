"""
oak_d_with_imu.py — OakD camera part with the OAK-D Wide Pro's onboard
BNO086 IMU enabled on the same depthai pipeline.

Subclasses donkeycar.parts.oak_d.OakD. Camera behavior and run_threaded()
signature are unchanged: still returns (color_image, depth_image). The IMU
runs in parallel on the same depthai Device (the OAK only allows one host
connection, so it has to share the pipeline).

The IMU is consumed out-of-band by the fusion part via get_imu_data(),
not by the DonkeyCar bus — the bus runs at DRIVE_LOOP_HZ (~20 Hz) and
would downsample 50 Hz IMU data.

Wiring in manage.py:

    from donkeycar.parts.oak_d_with_imu import OakDWithImu
    cam = OakDWithImu(width=cfg.IMAGE_W, height=cfg.IMAGE_H, enable_imu=True)
    V.add(cam, outputs=['cam/image_array', 'cam/depth_array'], threaded=True)
    # keep `cam` reference around — the fusion part needs it.

Origin: built on top of donkeycar OakD for ECE/MAE 148 GPS/IMU fusion work.
"""
from __future__ import annotations

import threading
import time
from typing import Optional, Tuple

import depthai

from donkeycar.parts.oak_d import OakD, WIDTH, HEIGHT


# Default IMU report rate. The BNO086 supports up to 100 Hz; the ECE148
# Kalman filter was tuned around 50 Hz and that's plenty of bandwidth.
IMU_RATE_HZ_DEFAULT = 50

QuatT  = Tuple[float, float, float, float]   # (i, j, k, real)
AccelT = Tuple[float, float, float]          # (x, y, z) m/s^2
ImuSampleT = Tuple[QuatT, AccelT, float]      # (quat, lin_accel, monotonic_ts)


class OakDWithImu(OakD):
    """
    Drop-in replacement for OakD that also enables the OAK-D Wide Pro's
    onboard BNO086 IMU on the same depthai pipeline.

    Pass enable_imu=False to get plain OakD behavior.
    """

    def __init__(
        self,
        width: int = WIDTH,
        height: int = HEIGHT,
        enable_rgb: bool = True,
        enable_depth: bool = True,
        enable_imu: bool = True,
        imu_rate_hz: int = IMU_RATE_HZ_DEFAULT,
        device_id: Optional[str] = None,
    ) -> None:
        # We deliberately do NOT call super().__init__() — the parent's
        # __init__ constructs the pipeline AND opens the depthai Device in
        # the same call. Once the Device is open the pipeline is locked
        # and no more nodes can be added. Instead we replicate the parent's
        # init steps with the IMU node inserted before the Device opens.

        self.device_id = device_id
        self.enable_rgb = enable_rgb
        self.enable_depth = enable_depth
        self.enable_imu = enable_imu
        self.imu_rate_hz = imu_rate_hz

        self.width = width
        self.height = height
        self.resize = (width != WIDTH) or (height != HEIGHT)
        if self.resize:
            print(
                f"OakDWithImu: output images will be resized from "
                f"{(WIDTH, HEIGHT)} to {(self.width, self.height)} via OpenCV. "
                f"Device resolution in use is 640x480."
            )

        self.pipeline = None
        self.oak_d_device = None
        self.imu_queue = None

        if self.enable_rgb or self.enable_depth or self.enable_imu:
            self.pipeline = depthai.Pipeline()
            device_info = self.get_depthai_device_info(device_id)

            if self.enable_depth:
                self.setup_depth_camera(WIDTH, HEIGHT)
            if self.enable_rgb:
                self.setup_rgb_camera(WIDTH, HEIGHT)
            if self.enable_imu:
                self._setup_imu(self.imu_rate_hz)

            self.oak_d_device = depthai.Device(self.pipeline, device_info)

            if self.enable_imu:
                # Open the IMU queue once after the device is up.
                # depthai queues are thread-safe; the fusion thread polls
                # this queue independently of the camera _poll() loop.
                self.imu_queue = self.oak_d_device.getOutputQueue(
                    name="imu", maxSize=50, blocking=False
                )

        # Frame state (matches parent class).
        self.color_image = None
        self.depth_image = None
        self.frame_count = 0
        self.start_time = time.time()
        self.frame_time = self.start_time

        # Cached latest IMU sample (for diagnostics / non-realtime callers).
        self._imu_lock = threading.Lock()
        self._last_sample: Optional[ImuSampleT] = None

        self.running = True

    # ------------------------------------------------------------------
    # Pipeline construction
    # ------------------------------------------------------------------

    def _setup_imu(self, rate_hz: int) -> None:
        imu = self.pipeline.create(depthai.node.IMU)
        xout = self.pipeline.create(depthai.node.XLinkOut)
        xout.setStreamName("imu")

        # GAME_ROTATION_VECTOR: orientation quaternion without magnetometer
        # drift (relative heading; the BNO086 still tracks it on-chip).
        # LINEAR_ACCELERATION: acceleration in body frame, gravity removed
        # by the BNO086 firmware. Lands in IMUPacket.acceleroMeter on
        # depthai 2.x — the same Python field as ACCELEROMETER_RAW would.
        imu.enableIMUSensor(depthai.IMUSensor.GAME_ROTATION_VECTOR, rate_hz)
        imu.enableIMUSensor(depthai.IMUSensor.LINEAR_ACCELERATION,  rate_hz)

        # Fire one packet per report so latency stays low; allow up to 10
        # batched if the host falls behind.
        imu.setBatchReportThreshold(1)
        imu.setMaxBatchReports(10)

        imu.out.link(xout.input)

    # ------------------------------------------------------------------
    # IMU read API (called from the fusion thread at ~50 Hz)
    # ------------------------------------------------------------------

    def get_imu_data(self) -> Optional[ImuSampleT]:
        """
        Drain the IMU queue and return the latest sample as
        (quat, lin_accel, monotonic_ts).

          quat       : (i, j, k, real)  game rotation vector
          lin_accel  : (x, y, z)        m/s^2, body frame, gravity removed
          monotonic_ts: time.monotonic() at the moment of read

        Returns None if no new IMU packet has arrived since the last call.
        Thread-safe.
        """
        if self.imu_queue is None:
            return None

        # Drain: callers want freshness, not history. tryGet() is non-blocking.
        latest = None
        while True:
            msg = self.imu_queue.tryGet()
            if msg is None:
                break
            if msg.packets:
                latest = msg.packets[-1]

        if latest is None:
            return None

        rv = latest.rotationVector
        ac = latest.acceleroMeter  # gravity-removed because LINEAR_ACCELERATION is the enabled report
        sample: ImuSampleT = (
            (float(rv.i), float(rv.j), float(rv.k), float(rv.real)),
            (float(ac.x), float(ac.y), float(ac.z)),
            time.monotonic(),
        )

        with self._imu_lock:
            self._last_sample = sample

        return sample

    def get_last_imu(self) -> Optional[ImuSampleT]:
        """Return the cached last sample without polling. Thread-safe."""
        with self._imu_lock:
            return self._last_sample
