#!/usr/bin/env bash
set -euo pipefail

: "${MASSIVA_API_KEY:?set MASSIVA_API_KEY}"
: "${MASSIVA_MESSAGE_IDS:?set MASSIVA_MESSAGE_IDS (comma-separated, 1-10)}"
BASE_URL="${MASSIVA_BASE_URL:-https://client.massiva.com/api/v1}"

curl -sS -G "$BASE_URL/edrs" \
  --data-urlencode "messageIds=${MASSIVA_MESSAGE_IDS}" \
  -H "X-API-Key: $MASSIVA_API_KEY" \
  -H 'Accept: application/json' \
  | jq '.data[] | {messageId, channelType, mdnStatus, isSent, isDelivered, isSeen, rate, finalCost, errorMessage, timeSent, timeDelivered}'
