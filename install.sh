#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
INSTALL_APP="${SNOWDOCK_INSTALL_DIR:-$HOME/Applications}/SnowDock.app"
BIN_DIR="${SNOWDOCK_BIN_DIR:-$HOME/.local/bin}"

# If invoked via curl | bash outside a cloned repo, clone to a temp directory first
if [[ ! -f "$ROOT_DIR/scripts/build.sh" ]]; then
  TMP_DIR="$(mktemp -d)"
  trap 'rm -rf "$TMP_DIR"' EXIT
  echo "Cloning SnowDock..."
  git clone --depth 1 https://github.com/Oyetomi/snowdock.git "$TMP_DIR/snowdock"
  ROOT_DIR="$TMP_DIR/snowdock"
fi

"$ROOT_DIR/scripts/build.sh"

mkdir -p "$(dirname "$INSTALL_APP")" "$BIN_DIR"

# Quit any existing running SnowDock cleanly before replacing
pkill -f "SnowDock.app/Contents/MacOS/SnowDock" 2>/dev/null || true
rm -rf "$INSTALL_APP"
cp -R "$ROOT_DIR/build/SnowDock.app" "$INSTALL_APP"

# Install lightweight CLI wrapper (`snowdock`, `snowdock --toggle`, `snowdock --quit`)
cat > "$BIN_DIR/snowdock" <<WRAPPER
#!/usr/bin/env bash
set -euo pipefail
APP="$INSTALL_APP"
case "\${1:-}" in
  --quit|quit)
    "\$APP/Contents/MacOS/SnowDock" --quit
    ;;
  --version|-v|--help|-h)
    "\$APP/Contents/MacOS/SnowDock" "\$1"
    ;;
  *)
    open -g -n -a "\$APP"
    ;;
esac
WRAPPER
chmod +x "$BIN_DIR/snowdock"

echo ""
echo "Installed SnowDock:"
echo "  App: $INSTALL_APP"
echo "  CLI: $BIN_DIR/snowdock"
echo ""
echo "Launching SnowDock now..."
open -g -a "$INSTALL_APP"
echo "Done! Look for the ❄ icon in your macOS menu bar and focus your IDE."
