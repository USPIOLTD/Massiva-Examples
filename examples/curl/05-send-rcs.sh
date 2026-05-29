#!/usr/bin/env bash
set -euo pipefail

# NOTE: This script targets a channel that is not yet enabled on the Massiva platform.
# Scheduled activation: Q3 2026. Until then, sends will be rejected by the platform.

: "${MASSIVA_API_KEY:?set MASSIVA_API_KEY}"
: "${MASSIVA_RCS_SENDER:?set MASSIVA_RCS_SENDER (e.g. 104594471418892442531)}"
: "${MASSIVA_TO:?set MASSIVA_TO (e.g. 905063565285)}"
BASE_URL="${MASSIVA_BASE_URL:-https://client.massiva.com/api/v1}"
WEBHOOK="${MASSIVA_WEBHOOK:-https://webhook.site/}"

curl -sS -X POST "$BASE_URL/messages" \
  -H "X-API-Key: $MASSIVA_API_KEY" \
  -H 'Content-Type: application/json' \
  -d @- <<EOF | jq .
{
  "contact":  "${MASSIVA_TO}",
  "channel":  2,
  "senderId": "${MASSIVA_RCS_SENDER}",
  "webhook":  "${WEBHOOK}",
  "payload": {
    "textMessage": "Hello from OMNI_API via RCS"
  }
}
EOF
