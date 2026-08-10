#!/bin/bash
# Stop Home Assistant Core
pkill -f "hass -c.*homeassistant" 2>/dev/null
echo "Home Assistant stopped."
