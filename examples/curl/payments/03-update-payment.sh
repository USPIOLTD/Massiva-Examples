#!/usr/bin/env bash
set -euo pipefail

: "${MASSIVA_PRIVATE_TOKEN:?set MASSIVA_PRIVATE_TOKEN}"
: "${MASSIVA_PAYMENT_ID:?set MASSIVA_PAYMENT_ID}"
BASE_URL="${MASSIVA_BASE_URL:-https://client.massiva.com/api/v1}"
STATUS="${MASSIVA_STATUS:-1}"

curl -sS -X PUT "$BASE_URL/payments/${MASSIVA_PAYMENT_ID}" \
  -H "X-Private-Token: $MASSIVA_PRIVATE_TOKEN" \
  -H 'Content-Type: application/json' \
  -d @- <<EOF | jq .
{
  "status":      ${STATUS},
  "description": "Updated by examples/curl/payments/03-update-payment.sh at $(date -u +%FT%TZ)"
}
EOF
