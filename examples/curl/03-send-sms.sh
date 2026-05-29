#!/usr/bin/env bash
set -euo pipefail

: "${MASSIVA_API_KEY:?set MASSIVA_API_KEY}"
: "${MASSIVA_SMS_SENDER:?set MASSIVA_SMS_SENDER (e.g. MASSIVA)}"
: "${MASSIVA_TO:?set MASSIVA_TO (e.g. 905063565285)}"
BASE_URL="${MASSIVA_BASE_URL:-https://client.massiva.com/api/v1}"
WEBHOOK="${MASSIVA_WEBHOOK:-https://webhook.site/}"
BATCH_ID="${MASSIVA_BATCH_ID:-$(date -u +%Y%m%dT%H%M%SZ)}"

curl -sS -X POST "$BASE_URL/messages" \
  -H "X-API-Key: $MASSIVA_API_KEY" \
  -H 'Content-Type: application/json' \
  -d @- <<EOF | jq .
{
  "contact":    "${MASSIVA_TO}",
  "channel":    1,
  "senderId":   "${MASSIVA_SMS_SENDER}",
  "payload":    { "text": "Hello from OMNI_API at $(date -u +%FT%TZ)" },
  "webhook":    "${WEBHOOK}",
  "clientInfo": "batchId=${BATCH_ID}"
}
EOF
