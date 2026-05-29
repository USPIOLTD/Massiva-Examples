#!/usr/bin/env bash
set -euo pipefail

# NOTE: This script targets a channel that is not yet enabled on the Massiva platform.
# Scheduled activation: Q3 2026. Until then, sends will be rejected by the platform.

: "${MASSIVA_API_KEY:?set MASSIVA_API_KEY}"
: "${MASSIVA_WA_SENDER:?set MASSIVA_WA_SENDER}"
: "${MASSIVA_WA_NAMESPACE:?set MASSIVA_WA_NAMESPACE}"
: "${MASSIVA_WA_TEMPLATE:?set MASSIVA_WA_TEMPLATE}"
: "${MASSIVA_SMS_SENDER:?set MASSIVA_SMS_SENDER}"
: "${MASSIVA_TO:?set MASSIVA_TO}"
BASE_URL="${MASSIVA_BASE_URL:-https://client.massiva.com/api/v1}"
WEBHOOK="${MASSIVA_WEBHOOK:-https://webhook.site/}"
CODE="${MASSIVA_OTP_CODE:-123456}"

curl -sS -X POST "$BASE_URL/omnimessages" \
  -H "X-API-Key: $MASSIVA_API_KEY" \
  -H 'Content-Type: application/json' \
  -d @- <<EOF | jq .
{
  "contact":  "${MASSIVA_TO}",
  "webhook":  "${WEBHOOK}",
  "isOtp":    true,
  "cooldown": 86400,
  "messages": [
    {
      "channel":   4,
      "contact":   "${MASSIVA_TO}",
      "senderId":  "${MASSIVA_WA_SENDER}",
      "successOn": "delivered",
      "timeout":   600,
      "payload": {
        "type": "template",
        "template": {
          "namespace": "${MASSIVA_WA_NAMESPACE}",
          "name":      "${MASSIVA_WA_TEMPLATE}",
          "language":  { "policy": "deterministic", "code": "en_US" },
          "components": [
            { "type": "body",
              "parameters": [
                { "type": "text", "text": "Booking.com" },
                { "type": "text", "text": "${CODE}" }
              ] }
          ]
        }
      }
    },
    {
      "channel":   1,
      "contact":   "${MASSIVA_TO}",
      "senderId":  "${MASSIVA_SMS_SENDER}",
      "successOn": "sent",
      "payload": {
        "text": "Your verification code is ${CODE}"
      }
    }
  ]
}
EOF
