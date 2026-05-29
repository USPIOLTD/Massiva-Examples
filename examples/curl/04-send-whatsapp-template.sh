#!/usr/bin/env bash
set -euo pipefail

# NOTE: This script targets a channel that is not yet enabled on the Massiva platform.
# Scheduled activation: Q3 2026. Until then, sends will be rejected by the platform.

: "${MASSIVA_API_KEY:?set MASSIVA_API_KEY}"
: "${MASSIVA_WA_SENDER:?set MASSIVA_WA_SENDER (e.g. 1234567890 - WABA phone)}"
: "${MASSIVA_WA_NAMESPACE:?set MASSIVA_WA_NAMESPACE (e.g. 9b6b4fcb_da19_4a26_8fe8_78074a91b584)}"
: "${MASSIVA_WA_TEMPLATE:?set MASSIVA_WA_TEMPLATE (e.g. verification_code)}"
: "${MASSIVA_TO:?set MASSIVA_TO (e.g. 905063565285)}"
CODE="${1:-${MASSIVA_OTP_CODE:-123456}}"
BASE_URL="${MASSIVA_BASE_URL:-https://client.massiva.com/api/v1}"
WEBHOOK="${MASSIVA_WEBHOOK:-https://webhook.site/}"

curl -sS -X POST "$BASE_URL/messages" \
  -H "X-API-Key: $MASSIVA_API_KEY" \
  -H 'Content-Type: application/json' \
  -d @- <<EOF | jq .
{
  "contact":  "${MASSIVA_TO}",
  "channel":  4,
  "senderId": "${MASSIVA_WA_SENDER}",
  "isOtp":    true,
  "webhook":  "${WEBHOOK}",
  "payload": {
    "type": "template",
    "template": {
      "namespace": "${MASSIVA_WA_NAMESPACE}",
      "name":      "${MASSIVA_WA_TEMPLATE}",
      "language":  { "policy": "deterministic", "code": "en_US" },
      "components": [
        {
          "type": "body",
          "parameters": [
            { "type": "text", "text": "Booking.com" },
            { "type": "text", "text": "${CODE}" }
          ]
        }
      ]
    }
  }
}
EOF
