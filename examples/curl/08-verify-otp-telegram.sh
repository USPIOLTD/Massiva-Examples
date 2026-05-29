#!/usr/bin/env bash
set -euo pipefail

: "${MASSIVA_API_KEY:?set MASSIVA_API_KEY}"
: "${MASSIVA_TG_SENDER:?set MASSIVA_TG_SENDER (e.g. transit)}"
: "${MASSIVA_TO:?set MASSIVA_TO}"
BASE_URL="${MASSIVA_BASE_URL:-https://client.massiva.com/api/v1}"
WEBHOOK="${MASSIVA_WEBHOOK:-https://webhook.site/}"

echo "1) Sending Telegram Gateway OTP..."
SEND_RESP=$(curl -sS -X POST "$BASE_URL/messages" \
  -H "X-API-Key: $MASSIVA_API_KEY" \
  -H 'Content-Type: application/json' \
  -d @- <<EOF
{
  "channel":  8,
  "contact":  "${MASSIVA_TO}",
  "senderId": "${MASSIVA_TG_SENDER}",
  "isOtp":    true,
  "webhook":  "${WEBHOOK}",
  "payload":  { "code_length": 5, "ttl": 300 }
}
EOF
)

echo "$SEND_RESP" | jq .
MESSAGE_ID=$(echo "$SEND_RESP" | jq -r '.data.messageId')
echo "messageId=$MESSAGE_ID"

read -r -p "Type the OTP the user received: " CODE

echo "2) Verifying..."
curl -sS -X POST "$BASE_URL/messages/verification" \
  -H "X-API-Key: $MASSIVA_API_KEY" \
  -H 'Content-Type: application/json' \
  -d @- <<EOF | jq .
{
  "messageId": "${MESSAGE_ID}",
  "code":      "${CODE}"
}
EOF
