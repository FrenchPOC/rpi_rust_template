#!/usr/bin/env bash

set -eux

TARGET_TRIPLE="${1:-}"

if [[ -z "${CROSS_DEB_ARCH:-}" ]]; then
    echo "CROSS_DEB_ARCH is not set"
    exit 1
fi

echo "Installing cross build dependencies for ${TARGET_TRIPLE} (${CROSS_DEB_ARCH})"

dpkg --add-architecture "${CROSS_DEB_ARCH}"
apt-get update
apt-get install -y --no-install-recommends \
    libudev-dev:${CROSS_DEB_ARCH} \
    libinput-dev:${CROSS_DEB_ARCH} \
    libgbm-dev:${CROSS_DEB_ARCH} \
    libdrm-dev:${CROSS_DEB_ARCH} \
    libxkbcommon-dev:${CROSS_DEB_ARCH} \
    libfontconfig1-dev:${CROSS_DEB_ARCH}
