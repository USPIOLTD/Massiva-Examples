#!/usr/bin/env bash
set -euo pipefail

: "${MASSIVA_API_KEY:?set MASSIVA_API_KEY (scope: Recipients)}"
: "${MASSIVA_TO:?set MASSIVA_TO (e.g. 48732231255)}"
BASE_URL="${MASSIVA_BASE_URL:-https://client.massiva.com/api/v1}"

curl -sS -X PUT "$BASE_URL/recipient/recipients" \
  -H "X-API-Key: $MASSIVA_API_KEY" \
  -H 'Content-Type: application/json' \
  -d @- <<EOF | jq .
{
  "phoneNumber": "${MASSIVA_TO}",
  "name":        "Alice (updated)",
  "tags":        ["demo-updated"],
  "attributes":  { "Age": 31 }
}
EOF
