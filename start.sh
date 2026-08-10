#!/bin/bash
# Start Home Assistant Core
# Run from ~/homeassistant/ directory
HA_DIR="$(cd "$(dirname "$0")" && pwd)"
echo "Starting Home Assistant from $HA_DIR..."
source venv/bin/activate
exec hass -c "$HA_DIR"
