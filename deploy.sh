#!/bin/bash
set -e

# Usage: ./deploy.sh [debug|release]
# Default: release

BUILD_MODE="${1:-release}"

if [[ "$BUILD_MODE" != "debug" && "$BUILD_MODE" != "release" ]]; then
    echo "Error: Invalid build mode. Use 'debug' or 'release'"
    echo "Usage: $0 [debug|release]"
    exit 1
fi

TARGET="aarch64-unknown-linux-gnu"
REMOTE_USER="{{remote_user}}"
REMOTE_HOST="{{deploy_ip}}"

if [[ "$BUILD_MODE" == "release" ]]; then
    BINARY_PATH="target/$TARGET/release/{{crate_name}}"
    REMOTE_PATH="/home/{{remote_user}}/prod/"
else
    BINARY_PATH="target/$TARGET/debug/{{crate_name}}"
    REMOTE_PATH="/home/{{remote_user}}/dev/"
fi

if [[ ! -f "$BINARY_PATH" ]]; then
    echo "Error: Binary not found at $BINARY_PATH"
    echo "Please run ./build.sh $BUILD_MODE first"
    exit 1
fi

echo "Deploying $BUILD_MODE binary to $REMOTE_USER@$REMOTE_HOST:$REMOTE_PATH"
scp "$BINARY_PATH" "$REMOTE_USER@$REMOTE_HOST:$REMOTE_PATH"

echo "Deployment complete!"
echo "To run on target: ssh $REMOTE_USER@$REMOTE_HOST './{{crate_name}}'"
