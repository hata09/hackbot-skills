---
name: websocket-xss
description: Test WebSocket endpoints of in-scope apps — cross-site WebSocket hijacking (missing Origin validation + cookie auth), message injection (XSS/SQLi/cmd via WS frames), and WS message → DOM sink flows. Use when the task mentions "WebSocket", "CSWSH", "WebSocket hijacking", "wss", "WS message injection".
---

# websocket-xss

WebSockets bypass the same-origin policy only if the server checks `Origin` — many don't, so a page on evil.com can open `wss://app.target.com/chat` with the victim's cookies (CSWSH): read their private messages, send as them. Second, WS messages are just another input channel: if message content is rendered into the DOM (chat, notifications, live dashboards) without sanitization, it's stored/reflected XSS over WS; if it hits SQL/shell, it's injection over WS. Map WS endpoints from JS (`new WebSocket(...)` in `js-files.txt`), check Origin validation, then test message flows as another user.

## Scope guard

Load `scope.json` via `scope-guard`; in-scope hosts only. CSWSH PoC page served locally, only against your own test session — never a real user's. Marker payloads for message injection.

## Run

1. Find WS endpoints: `rg 'new WebSocket|wss?://' js corpus` → `ws-endpoints.txt`.
2. Origin check: connect from a different origin (local HTML page / Burp) with your session cookie — if handshake succeeds (101) → CSWSH lead; then read/send messages as the victim session.
3. Message injection: send crafted WS frames (JSON with HTML payload) to chat/notification endpoints; check the receiving clients' DOM for execution (headless browser + screenshot) — XSS over WS.
4. Message → server sinks: SQLi/cmd injection payloads in WS frames (same detection as HTTP: errors, time, OOB).
5. Rank **Leads** (endpoint, flaw: origin|message-xss|injection, proof, severity_hint) in report + JSON.

## Outputs

Under `outputs/vulns/<D>/`: `ws-endpoints.txt`, `websocket-leads.json` (`[{ "endpoint", "flaw", "proof", "severity_hint" }]`), `websocket-xss.md` (with Leads); append to `notes/`.

**Feeds**: confirmed leads → `04-reporting/triage-findings`. Details: `reference.md`; examples: `examples.md`.
