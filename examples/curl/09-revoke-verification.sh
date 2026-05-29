#!/usr/bin/env bash
set -euo pipefail

: "${MASSIVA_API_KEY:?set MASSIVA_API_KEY}"
: "${MASSIVA_MESSAGE_ID:?set MASSIVA_MESSAGE_ID (a Telegram Gateway OTP messageId)}"
BASE_URL="${MASSIVA_BASE_URL:-https://client.massiva.com/api/v1}"

curl -sS -X POST "$BASE_URL/messages/revoke" \
  -H "X-API-Key: $MASSIVA_API_KEY" \
  -H 'Content-Type: application/json' \
  -d @- <<EOF | jq .
{
  "messageId": "${MASSIVA_MESSAGE_ID}"
}
EOF
