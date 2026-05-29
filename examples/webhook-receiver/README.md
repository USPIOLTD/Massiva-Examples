# Local webhook receiver

A minimal Node/Express receiver that pretty-prints Massiva webhook events. Use it for local end-to-end happy-path testing of:

- OMNI sends (`POST /messages`, `POST /omnimessages`) — at `WEBHOOK_PATH` (default `/hooks/massiva`).
- Broadcast launches (`POST /broadcast/broadcasts`) — at `BROADCAST_WEBHOOK_PATH` (default `/hooks/broadcast`).

## Run

```bash
cd examples/webhook-receiver
npm install
PORT=8080 npm start
```

Listens on:

- `http://localhost:$PORT$WEBHOOK_PATH` (default `http://localhost:8080/hooks/massiva`) — OMNI events.
- `http://localhost:$PORT$BROADCAST_WEBHOOK_PATH` (default `http://localhost:8080/hooks/broadcast`) — Broadcast status.

For the platform to be able to call it from the public Internet, expose your local port with a tunnel:

```bash
# pick one
ngrok http 8080
cloudflared tunnel --url http://localhost:8080
```

…and use the public URL (with `/hooks/massiva` or `/hooks/broadcast` appended) as the `webhook` field in your request body.

## Test it without the platform

Replay the canned payloads from this folder:

```bash
curl -X POST http://localhost:8080/hooks/massiva \
  -H 'Content-Type: application/json' \
  --data @sample-messageStatus.json

curl -X POST http://localhost:8080/hooks/massiva \
  -H 'Content-Type: application/json' \
  --data @sample-message-mo.json

curl -X POST http://localhost:8080/hooks/broadcast \
  -H 'Content-Type: application/json' \
  --data @sample-broadcast-status.json

curl -X POST http://localhost:8080/hooks/broadcast \
  -H 'Content-Type: application/json' \
  --data @sample-broadcast-failed.json
```

The receiver prints structured one-line summaries:

- OMNI `messageStatus` — delivery lifecycle (`sent` / `delivered` / `displayed` / `failed` / `undeliverable`).
- OMNI `message` — inbound MO message from the recipient.
- Broadcast `broadcastStatus` — campaign-level (`STARTED` / `FINISHED` / `FAILED` / …).

## Notes

- The receiver always replies `200 OK` — production code should queue work behind the ack to satisfy the platform's tight response window.
- OMNI webhook resolution order and Broadcast webhook payload are documented on the [Massiva Developer Portal](https://dev.massiva.com/).
