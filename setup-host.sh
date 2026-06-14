#!/usr/bin/env bash
# ============================================================================
# setup-host.sh — one-time bootstrap for a fresh Raspberry Pi 5 + Bookworm
# host running the WI26 DonkeyCar Docker stack.
#
# Idempotent: safe to run repeatedly. Will not overwrite an existing .env.
#
# Usage:
#   sudo ./setup-host.sh
# ============================================================================
set -euo pipefail

# ---- preflight --------------------------------------------------------------
if [[ $EUID -ne 0 ]]; then
  echo "[!] Re-running with sudo..."
  exec sudo -E bash "$0" "$@"
fi

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REAL_USER="${SUDO_USER:-${USER}}"
echo "[*] Repo dir: $REPO_DIR"
echo "[*] Setting up for user: $REAL_USER"
echo

# ---- 1. APT baseline --------------------------------------------------------
echo "[1/5] Installing apt baseline..."
apt-get update -qq
apt-get install -y --no-install-recommends \
  ca-certificates curl git i2c-tools joystick jstest-gtk evtest usbutils \
  >/dev/null
echo "      ok"
echo

# ---- 2. Docker engine -------------------------------------------------------
echo "[2/5] Verifying Docker engine + compose plugin..."
if ! command -v docker >/dev/null 2>&1; then
  echo "      Docker not found. Installing via official convenience script..."
  curl -fsSL https://get.docker.com | sh
fi
if ! docker compose version >/dev/null 2>&1; then
  echo "      Installing docker-compose plugin..."
  apt-get install -y docker-compose-plugin docker-buildx-plugin >/dev/null
fi
echo "      $(docker --version)"
echo "      $(docker compose version)"
echo

# ---- 3. User groups ---------------------------------------------------------
echo "[3/5] Adding $REAL_USER to docker, dialout, plugdev, input, video, i2c, gpio..."
usermod -aG docker,dialout,plugdev,input,video,i2c,gpio "$REAL_USER"
echo "      ok (log out + back in for group changes to apply)"
echo

# ---- 4. udev rules ----------------------------------------------------------
echo "[4/5] Installing udev rules from src/host/udev/..."
for rules in "$REPO_DIR"/src/host/udev/*.rules; do
  fname=$(basename "$rules")
  cp "$rules" "/etc/udev/rules.d/$fname"
  echo "      /etc/udev/rules.d/$fname"
done
udevadm control --reload-rules
udevadm trigger
echo "      reloaded"
echo

# ---- 5. /boot/firmware/config.txt (enable I2C) ------------------------------
echo "[5/5] Verifying I2C is enabled in /boot/firmware/config.txt..."
CONFIG=/boot/firmware/config.txt
if ! grep -q '^dtparam=i2c_arm=on' "$CONFIG"; then
  echo 'dtparam=i2c_arm=on' >> "$CONFIG"
  echo "      added dtparam=i2c_arm=on (reboot required)"
  REBOOT_NEEDED=1
else
  echo "      already enabled"
fi
echo

# ---- .env stub at project root ---------------------------------------------
if [[ ! -f "$REPO_DIR/.env" && -f "$REPO_DIR/.env.example" ]]; then
  cp "$REPO_DIR/.env.example" "$REPO_DIR/.env"
  chown "$REAL_USER:$REAL_USER" "$REPO_DIR/.env"
  echo "[+] Created .env from .env.example — fill in your values:"
  echo "    nano $REPO_DIR/.env"
  echo
fi

# ---- summary ----------------------------------------------------------------
echo "============================================================================"
echo "  Host setup complete."
echo
echo "  Next:"
echo "    1. Log out and log back in (or run 'newgrp docker') so group changes apply."
if [[ -n "${REBOOT_NEEDED:-}" ]]; then
  echo "    2. Reboot the Pi to activate I2C: sudo reboot"
  echo "    3. After reboot:"
  STEP=4
else
  STEP=2
fi
echo "    ${STEP}. Plug hardware: OAK-D + Point One into the two USB-3 (blue) ports;"
echo "       VESC and F710 receiver into any USB-2 port."
echo "    $((STEP+1)). Verify symlinks: ls -l /dev/donkey-*"
echo "    $((STEP+2)). Edit secrets/.env (Polaris credentials, hostname)."
echo "    $((STEP+3)). cd $REPO_DIR && docker compose --profile fused up"
echo "============================================================================"
