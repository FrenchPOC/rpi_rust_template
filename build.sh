#!/usr/bin/env bash

set -euo pipefail

# Usage: ./build.sh [debug|release]
# Default mode: release

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

usage() {
    echo "Usage: $0 [debug|release]"
    echo ""
    echo "Examples:"
    echo "  $0"
    echo "  $0 debug"
}

BUILD_MODE="${1:-release}"
TARGET="${TARGET:-aarch64-unknown-linux-gnu}"

case "$BUILD_MODE" in
    debug|release)
        ;;
    *)
        echo "Error: invalid build mode '$BUILD_MODE'"
        usage
        exit 1
        ;;
esac

if ! command -v cross >/dev/null 2>&1; then
    echo "Error: 'cross' is not installed."
    echo "Install it with:"
    echo "  cargo install cross --git https://github.com/cross-rs/cross"
    exit 1
fi

if ! command -v docker >/dev/null 2>&1; then
    echo "Error: Docker is required for cross-compilation but was not found."
    exit 1
fi

if ! docker info >/dev/null 2>&1; then
    echo "Error: Docker is installed but the daemon is not reachable."
    echo "Start Docker, then rerun the build."
    exit 1
fi

BINARY_DIR="target/$TARGET/$BUILD_MODE"
BINARY_PATH="$BINARY_DIR/{{crate_name}}"

echo "Building {{crate_name}}"
echo "  target:   $TARGET"
echo "  mode:     $BUILD_MODE"

BUILD_ARGS=(
    build
    --target "$TARGET"
)

if [[ "$BUILD_MODE" == "release" ]]; then
    BUILD_ARGS+=(--release)
fi

cross "${BUILD_ARGS[@]}"

echo ""
echo "Build complete: $BINARY_PATH"
