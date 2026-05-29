'use strict';

const express = require('express');

const PORT = parseInt(process.env.PORT || '8080', 10);
const PATH = process.env.WEBHOOK_PATH || '/hooks/massiva';
const BROADCAST_PATH = process.env.BROADCAST_WEBHOOK_PATH || '/hooks/broadcast';

const app = express();
app.use(express.json({ limit: '5mb' }));

function color(level) {
  const c = { info: '\x1b[36m', ok: '\x1b[32m', warn: '\x1b[33m', err: '\x1b[31m', dim: '\x1b[2m' };
  return c[level] || '';
}
const RESET = '\x1b[0m';

function log(level, ...args) {
  process.stdout.write(`${color(level)}[${new Date().toISOString()}]${RESET} `);
  console.log(...args);
}

app.post(PATH, (req, res) => {
  const evt = req.body || {};
  const kind = evt.event || 'unknown';

  if (kind === 'messageStatus') {
    const m = evt.message || {};
    log('info', `messageStatus: messageId=${m.messageId} channel=${m.channel} status=${m.status} contact=${m.contact} cost=${m.cost || '-'} omniTx=${m.omniTransactionId || '-'}`);
    if (evt.reason) log('warn', `  reason: code=${evt.reason.code} text="${evt.reason.text}"`);
  } else if (kind === 'message') {
    const m = evt.message || {};
    log('ok', `MO message: messageId=${m.messageId} channel=${m.channel} from=${m.contact} senderId=${m.senderId}`);
    log('dim', '  payload:', JSON.stringify(m.payload));
  } else {
    log('warn', 'Unknown event payload:', JSON.stringify(evt));
  }
  res.status(200).end();
});

app.post(BROADCAST_PATH, (req, res) => {
  const evt = req.body || {};
  if (evt.broadcastId !== undefined) {
    log('info', `broadcastStatus: broadcastId=${evt.broadcastId} status=${evt.status} webhook=${evt.webhook || '-'}`);
    if (evt.message) log('warn', `  message: ${evt.message}`);
  } else {
    log('warn', 'Unknown broadcast payload:', JSON.stringify(evt));
  }
  res.status(200).end();
});

app.get('/healthz', (_req, res) => res.json({ ok: true }));

app.use((req, res) => res.status(404).json({ error: 'not found', path: req.path }));

app.listen(PORT, () => {
  log('info', `Massiva webhook receiver listening:`);
  log('info', `  OMNI       → http://0.0.0.0:${PORT}${PATH}`);
  log('info', `  Broadcast  → http://0.0.0.0:${PORT}${BROADCAST_PATH}`);
  log('dim', `Try:`);
  log('dim', `  curl -X POST http://localhost:${PORT}${PATH} -H 'Content-Type: application/json' --data @sample-messageStatus.json`);
  log('dim', `  curl -X POST http://localhost:${PORT}${PATH} -H 'Content-Type: application/json' --data @sample-message-mo.json`);
  log('dim', `  curl -X POST http://localhost:${PORT}${BROADCAST_PATH} -H 'Content-Type: application/json' --data @sample-broadcast-status.json`);
});
