# Happy path — copy-pasteable walk-through

End-to-end run using curl + the local webhook receiver. Total time: ~5 minutes once you have an API key and at least one Active Sender.

## 0. Prerequisites

- A Massiva client account with at least one Active SMS Sender.
- API key (`X-API-Key`) — see the [Authentication guide](https://dev.massiva.com/) on the developer portal.
- `curl` and `jq` installed locally.
- A way to expose `localhost:8080` to the Internet (`ngrok`, `cloudflared`, …).

## 1. Start the local webhook receiver

```bash
cd examples/webhook-receiver
npm install
PORT=8080 WEBHOOK_PATH=/hooks/massiva npm start
```

In another terminal expose it:

```bash
ngrok http 8080
# copy the https://*.ngrok-free.app URL → that is $TUNNEL_URL
```

```bash
export MASSIVA_API_KEY=YOUR_KEY_HERE
export MASSIVA_BASE_URL=https://client.massiva.com/api/v1
export MASSIVA_TO=905063565285                       # recipient phone, no +
export MASSIVA_WEBHOOK="$TUNNEL_URL/hooks/massiva"
```

## 2. Discover channels & senders

```bash
bash examples/curl/01-list-channels.sh
bash examples/curl/02-list-senders.sh
```

Pick an Active SMS Sender from the output and:

```bash
export MASSIVA_SMS_SENDER=MASSIVA       # ← from the result above
```

## 3. Check balance (optional, recommended pre-flight)

```bash
curl -sS -H "X-API-Key: $MASSIVA_API_KEY" "$MASSIVA_BASE_URL/balance" | jq .
```

## 4. Send a single SMS

```bash
bash examples/curl/03-send-sms.sh
```

Expected response (truncated):

```json
{
  "error": false,
  "data": {
    "channel": 1,
    "transactionId": "95e3e0da-9684-4ba4-88a3-e9207ddeca05",
    "messageId":     "6719b5f4-36af-4fba-b111-49ff07f4f96b"
  }
}
```

Capture the `messageId`:

```bash
export MASSIVA_MESSAGE_IDS="6719b5f4-36af-4fba-b111-49ff07f4f96b"
```

## 5. Watch the webhook receiver

You should see:

```
[2026-05-14T08:11:01Z] messageStatus: messageId=6719b5f4-... channel=1 status=sent      contact=905063565285 cost=- omniTx=-
[2026-05-14T08:11:02Z] messageStatus: messageId=6719b5f4-... channel=1 status=delivered contact=905063565285 cost=0.018 omniTx=-
```

If you don't see events, check:

1. Tunnel is up and the `MASSIVA_WEBHOOK` URL is publicly reachable.
2. The Sender's `webhookUrl` (level 2 in the [webhook resolution order](https://dev.massiva.com/)) is not pointing somewhere else — request-body `webhook` overrides it though, so this should not be the issue here.
3. The API key's API access record has the `omni-api` scope.

## 6. Pull EDR for the message

```bash
bash examples/curl/07-get-edrs-by-messageids.sh
```

Sample output:

```json
{
  "messageId":     "6719b5f4-...",
  "channelType":   1,
  "mdnStatus":     "DELIVRD",
  "isSent":        true,
  "isDelivered":   true,
  "isSeen":        false,
  "rate":          0.018,
  "finalCost":     0.018,
  "errorMessage":  "",
  "timeSent":      "2026-05-14T08:11:01Z",
  "timeDelivered": "2026-05-14T08:11:02Z"
}
```

## 7. Try a fallback cascade (optional)

> Until WhatsApp is enabled in **Q3 2026**, this cascade will always fall through to the SMS step.

```bash
export MASSIVA_WA_SENDER=1234567890
export MASSIVA_WA_NAMESPACE=9b6b4fcb_da19_4a26_8fe8_78074a91b584
export MASSIVA_WA_TEMPLATE=verification_code
export MASSIVA_OTP_CODE=123456

bash examples/curl/06-send-omnimessage-fallback.sh
```

You will see (in the receiver) the WA attempt, then the SMS attempt if the WA one does not reach `delivered` within the configured timeout.

## 8. Telegram Gateway OTP (optional)

```bash
export MASSIVA_TG_SENDER=transit
bash examples/curl/08-verify-otp-telegram.sh
# the script prompts for the code the user typed
```

To explicitly cancel a pending OTP:

```bash
export MASSIVA_MESSAGE_ID="<messageId from step above>"
bash examples/curl/09-revoke-verification.sh
```

## What to do next

- Move webhook handling into your production service. See [Webhooks](https://dev.massiva.com/) on the developer portal.
- Wire up an EDR reconciliation job as a fallback path — see [Delivery statuses](https://dev.massiva.com/) on the developer portal.
- Import the [Postman collections](examples/postman/) and create per-environment variables for staging and production.
