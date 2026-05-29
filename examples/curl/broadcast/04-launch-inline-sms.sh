#!/usr/bin/env bash
set -euo pipefail

: "${MASSIVA_API_KEY:?set MASSIVA_API_KEY (scope: Broadcasts)}"
: "${MASSIVA_SMS_SENDER:?set MASSIVA_SMS_SENDER (e.g. MASSIVA)}"
: "${MASSIVA_TO:?set MASSIVA_TO (e.g. 4915735987904)}"
BASE_URL="${MASSIVA_BASE_URL:-https://client.massiva.com/api/v1}"
WEBHOOK="${MASSIVA_WEBHOOK:-https://webhook.site/}"
NAME="${MASSIVA_BROADCAST_NAME:-Inline SMS $(date -u +%Y%m%dT%H%M%SZ)}"

BODY_FILE=$(mktemp)
trap 'rm -f "$BODY_FILE"' EXIT

HTTP_CODE=$(curl -sS -o "$BODY_FILE" -w '%{http_code}' \
  -X POST "$BASE_URL/broadcast/broadcasts" \
  -H "X-API-Key: $MASSIVA_API_KEY" \
  -H 'Content-Type: application/json' \
  -d @- <<EOF
{
  "name":           "${NAME}",
  "description":    "Inline-payload broadcast (no template)",
  "launchTime":     "",
  "webhook":        "${WEBHOOK}",
  "recipientsList": [ { "phoneNumber": "${MASSIVA_TO}" } ],
  "payload": {
    "contentType":     1,
    "contentSettings": {
      "flowSteps": [
        {
          "channelType":       1,
          "senderId":          "${MASSIVA_SMS_SENDER}",
          "timeout":           172800,
          "deliveryCondition": "SUBMIT_SUCCESS",
          "contentPattern":    "Hello from inline broadcast at $(date -u +%FT%TZ)"
        }
      ]
    }
  }
}
EOF
)

echo "HTTP $HTTP_CODE"
if [[ -s "$BODY_FILE" ]]; then
  if jq -e . "$BODY_FILE" >/dev/null 2>&1; then
    jq . "$BODY_FILE"
  else
    cat "$BODY_FILE"
    echo
  fi
else
  echo "(empty body — successful launch returns 201/200 with no payload)"
fi

if [[ "$HTTP_CODE" =~ ^2 ]]; then
  exit 0
else
  exit 1
fi
