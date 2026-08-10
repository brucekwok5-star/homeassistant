#!/bin/bash
# HA TTS Cast Helper - uses refresh_token to get fresh access_token and send TTS
# Usage: ./tts_cast.sh "message" [entity_id]

MESSAGE="${1:-}"
ENTITY="${2:-media_player.ke_ting_2}"
AUTH_FILE="$HOME/homeassistant/auth_working.json"
HA_URL="http://localhost:8123"

if [ -z "$MESSAGE" ]; then
    echo "Usage: $0 \"message\" [entity_id]"
    exit 1
fi

if [ ! -f "$AUTH_FILE" ]; then
    echo "Error: auth_working.json not found"
    exit 1
fi

# Get refresh_token from auth file
REFRESH_TOKEN=$(python3 -c "import json; print(json.load(open('$AUTH_FILE'))['refresh_token'])")

# Exchange refresh_token for access_token
RESP=$(curl -s -X POST "$HA_URL/auth/token" \
    -H "Content-Type: application/x-www-form-urlencoded" \
    -d "grant_type=refresh_token&refresh_token=$REFRESH_TOKEN&client_id=http://localhost:8123/")

ACCESS_TOKEN=$(echo "$RESP" | python3 -c "import sys,json; print(json.load(sys.stdin)['access_token'])" 2>/dev/null)

if [ -z "$ACCESS_TOKEN" ]; then
    echo "Error: failed to get access_token: $RESP"
    exit 1
fi

# Send TTS
RESULT=$(curl -s -X POST "$HA_URL/api/services/tts/google_translate_say" \
    -H "Authorization: Bearer $ACCESS_TOKEN" \
    -H "Content-Type: application/json" \
    -d "{\"entity_id\": \"$ENTITY\", \"message\": \"$MESSAGE\"}")

if echo "$RESULT" | python3 -c "import sys,json; d=json.load(sys.stdin); print(d[0]['entity_id'])" 2>/dev/null; then
    echo "TTS sent: $MESSAGE -> $ENTITY"
else
    echo "TTS failed: $RESULT"
fi
