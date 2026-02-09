#!/usr/bin/env bash
#
# install-plugins.sh
#
# Download and install SolarMQTT + SolarWebSockets macOS simulator
# plugins for the Corona/Solar2D Simulator.
#
# Usage:
#   bash install-plugins.sh
#
# No gh CLI required -- uses curl only.

set -euo pipefail

PLUGINS_DIR="$HOME/Library/Application Support/Corona/Simulator/Plugins"
TMPDIR_BASE=$(mktemp -d)
trap 'rm -rf "$TMPDIR_BASE"' EXIT

SOLARMQTT_URL="https://github.com/platopus-systems/solar2d-plugins/releases/download/solarmqtt-latest/solarmqtt_mac-sim.tgz"
SOLARWEBSOCKETS_URL="https://github.com/platopus-systems/solar2d-plugins/releases/download/solarwebsockets-latest/solarwebsockets_mac-sim.tgz"

echo "Installing Solar2D simulator plugins to:"
echo "  $PLUGINS_DIR"
echo ""

mkdir -p "$PLUGINS_DIR"

# --- SolarMQTT ---
echo "Downloading SolarMQTT mac-sim..."
curl -fSL -o "$TMPDIR_BASE/solarmqtt_mac-sim.tgz" "$SOLARMQTT_URL"

echo "Extracting SolarMQTT..."
mkdir -p "$TMPDIR_BASE/solarmqtt"
tar -xzf "$TMPDIR_BASE/solarmqtt_mac-sim.tgz" -C "$TMPDIR_BASE/solarmqtt"

# Handle lib prefix rename (older releases have libplugin_solarmqtt.dylib)
if [ -f "$TMPDIR_BASE/solarmqtt/plugin_solarmqtt.dylib" ]; then
    MQTT_DYLIB="$TMPDIR_BASE/solarmqtt/plugin_solarmqtt.dylib"
elif [ -f "$TMPDIR_BASE/solarmqtt/libplugin_solarmqtt.dylib" ]; then
    mv "$TMPDIR_BASE/solarmqtt/libplugin_solarmqtt.dylib" "$TMPDIR_BASE/solarmqtt/plugin_solarmqtt.dylib"
    MQTT_DYLIB="$TMPDIR_BASE/solarmqtt/plugin_solarmqtt.dylib"
else
    echo "ERROR: No solarmqtt dylib found in archive"
    exit 1
fi

cp "$MQTT_DYLIB" "$PLUGINS_DIR/plugin_solarmqtt.dylib"
codesign -s - -f "$PLUGINS_DIR/plugin_solarmqtt.dylib" 2>/dev/null
echo "  Installed plugin_solarmqtt.dylib"

# --- SolarWebSockets ---
echo "Downloading SolarWebSockets mac-sim..."
curl -fSL -o "$TMPDIR_BASE/solarwebsockets_mac-sim.tgz" "$SOLARWEBSOCKETS_URL"

echo "Extracting SolarWebSockets..."
mkdir -p "$TMPDIR_BASE/solarwebsockets"
tar -xzf "$TMPDIR_BASE/solarwebsockets_mac-sim.tgz" -C "$TMPDIR_BASE/solarwebsockets"

if [ ! -f "$TMPDIR_BASE/solarwebsockets/plugin_solarwebsockets.dylib" ]; then
    echo "ERROR: No solarwebsockets dylib found in archive"
    exit 1
fi

cp "$TMPDIR_BASE/solarwebsockets/plugin_solarwebsockets.dylib" "$PLUGINS_DIR/plugin_solarwebsockets.dylib"
codesign -s - -f "$PLUGINS_DIR/plugin_solarwebsockets.dylib" 2>/dev/null
echo "  Installed plugin_solarwebsockets.dylib"

echo ""
echo "Done. Restart Corona Simulator to pick up the new plugins."
