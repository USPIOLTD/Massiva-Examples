#!/usr/bin/env bash
set -euo pipefail

: "${MASSIVA_PRIVATE_TOKEN:?set MASSIVA_PRIVATE_TOKEN}"
: "${MASSIVA_PAYMENT_ID:?set MASSIVA_PAYMENT_ID}"
BASE_URL="${MASSIVA_BASE_URL:-https://client.massiva.com/api/v1}"

curl -sS -X DELETE "$BASE_URL/payments/${MASSIVA_PAYMENT_ID}" \
  -H "X-Private-Token: $MASSIVA_PRIVATE_TOKEN" \
  -o /dev/null -w "HTTP %{http_code}\n"
