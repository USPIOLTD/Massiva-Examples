#!/usr/bin/env bash
set -euo pipefail

: "${MASSIVA_API_KEY:?set MASSIVA_API_KEY}"
BASE_URL="${MASSIVA_BASE_URL:-https://client.massiva.com/api/v1}"

curl -sS -X GET "$BASE_URL/senders" \
  -H "X-API-Key: $MASSIVA_API_KEY" \
  -H 'Accept: application/json' \
  | jq '.data[] | select(.status == 2) | {senderId, displayName, channel, webhookUrl}'
