#!/usr/bin/env bash
set -euo pipefail

# Payments uses X-Private-Token (BackOffice), NOT the regular MASSIVA_API_KEY.
: "${MASSIVA_PRIVATE_TOKEN:?set MASSIVA_PRIVATE_TOKEN (BackOffice token, separate from API key)}"
: "${MASSIVA_AGREEMENT_ID:?set MASSIVA_AGREEMENT_ID (numeric)}"
BASE_URL="${MASSIVA_BASE_URL:-https://client.massiva.com/api/v1}"
REF="${MASSIVA_REFERENCE_CODE:-TXN-$(date -u +%Y%m%dT%H%M%SZ)}"
AMOUNT="${MASSIVA_AMOUNT:-100.00}"
CURRENCY="${MASSIVA_CURRENCY:-USD}"

curl -sS -X POST "$BASE_URL/payments" \
  -H "X-Private-Token: $MASSIVA_PRIVATE_TOKEN" \
  -H 'Content-Type: application/json' \
  -d @- <<EOF | jq .
{
  "agreementId":           ${MASSIVA_AGREEMENT_ID},
  "date":                  "$(date -u +'%Y-%m-%d %H:%M:%S+0000')",
  "referenceCode":         "${REF}",
  "direction":             0,
  "paymentCurrencyAmount": ${AMOUNT},
  "paymentCurrencyCode":   "${CURRENCY}",
  "accountCurrencyAmount": ${AMOUNT},
  "status":                1,
  "description":           "Created by examples/curl/payments/01-create-payment.sh"
}
EOF
