#!/usr/bin/env bash
set -euo pipefail

: "${MASSIVA_API_KEY:?set MASSIVA_API_KEY (scope: Broadcasts)}"
: "${MASSIVA_SMS_SENDER:?set MASSIVA_SMS_SENDER (e.g. MASSIVA)}"
: "${MASSIVA_TO_LIST:?set MASSIVA_TO_LIST as a comma-separated list of E.164 phone numbers (e.g. 48123123123,48987654321)}"
BASE_URL="${MASSIVA_BASE_URL:-https://client.massiva.com/api/v1}"
WEBHOOK="${MASSIVA_WEBHOOK:-https://webhook.site/}"
NAME="${MASSIVA_BROADCAST_NAME:-Bulk SMS $(date -u +%Y%m%dT%H%M%SZ)}"
TEXT="${MASSIVA_SMS_TEXT:-Hello from Massiva bulk broadcast at $(date -u +%FT%TZ)}"

# Build the recipientsList JSON array from the comma-separated MASSIVA_TO_LIST.
# Phone numbers are trimmed; empty entries are filtered out.
RECIPIENTS=$(printf '%s' "$MASSIVA_TO_LIST" \
  | jq -Rc 'split(",")
            | map({ phoneNumber: (gsub("^\\s+|\\s+$"; "")) })
            | map(select(.phoneNumber != ""))')

if [[ "$(jq 'length' <<<"$RECIPIENTS")" -eq 0 ]]; then
  echo "MASSIVA_TO_LIST resolved to an empty recipient list; aborting." >&2
  exit 1
fi

BODY_FILE=$(mktemp)
trap 'rm -f "$BODY_FILE"' EXIT

HTTP_CODE=$(curl -sS -o "$BODY_FILE" -w '%{http_code}' \
  -X POST "$BASE_URL/broadcast/broadcasts" \
  -H "X-API-Key: $MASSIVA_API_KEY" \
  -H 'Content-Type: application/json' \
  -d @- <<EOF
{
  "name":           "${NAME}",
  "description":    "Bulk inline-payload SMS broadcast",
  "launchTime":     "",
  "webhook":        "${WEBHOOK}",
  "recipientsList": ${RECIPIENTS},
  "payload": {
    "contentType":     1,
    "contentSettings": {
      "flowSteps": [
        {
          "channelType":       1,
          "senderId":          "${MASSIVA_SMS_SENDER}",
          "timeout":           172800,
          "deliveryCondition": "SUBMIT_SUCCESS",
          "contentPattern":    "${TEXT}"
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
