#!/usr/bin/env bash
set -euo pipefail

INSTALL_APP="${SNOWDOCK_INSTALL_DIR:-$HOME/Applications}/SnowDock.app"
BIN_PATH="${SNOWDOCK_BIN_DIR:-$HOME/.local/bin}/snowdock"

pkill -f "SnowDock.app/Contents/MacOS/SnowDock" 2>/dev/null || true
rm -rf "$INSTALL_APP" "$BIN_PATH"

echo "Uninstalled SnowDock."
