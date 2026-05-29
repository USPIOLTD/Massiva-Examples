#!/usr/bin/env bash
set -euo pipefail

: "${MASSIVA_API_KEY:?set MASSIVA_API_KEY (scope: Broadcasts)}"
: "${MASSIVA_SMS_SENDER:?set MASSIVA_SMS_SENDER (e.g. MASSIVA)}"
BASE_URL="${MASSIVA_BASE_URL:-https://client.massiva.com/api/v1}"
NAME="${MASSIVA_TEMPLATE_NAME:-Demo SMS template $(date -u +%Y%m%dT%H%M%SZ)}"

curl -sS -X POST "$BASE_URL/broadcast/templates" \
  -H "X-API-Key: $MASSIVA_API_KEY" \
  -H 'Content-Type: application/json' \
  -d @- <<EOF | jq .
{
  "name":               "${NAME}",
  "description":        "Created by examples/curl/broadcast/02-create-sms-template.sh",
  "extraRecipientList": [],
  "filterList":         [],
  "tags":               [],
  "contentType":        1,
  "content": {
    "flowSteps": [
      {
        "channelType":       1,
        "senderId":          "${MASSIVA_SMS_SENDER}",
        "contentPattern":    "Hello {{attribute.name}}, this is a demo broadcast.",
        "deliveryCondition": "DELIVERY_SUCCESS",
        "timeout":           172800
      }
    ]
  }
}
EOF
