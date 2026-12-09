# oauth — Examples

Client: app.target.com "Login with ExampleIDP".

```bash
D=target.com
# discovery
curl -s "https://app.$D/.well-known/openid-configuration" | jq '{issuer, authorization_endpoint, token_endpoint, grant_types_supported, code_challenge_methods_supported}'

# authorize URL captured from the login button
AUTH="https://idp.example/authorize?response_type=code&client_id=APP&redirect_uri=https%3A%2F%2Fapp.$D%2Fcb&scope=openid+profile&state=xyz"

# redirect_uri loose-validation probes (own callback first)
for ru in "https://app.$D/cb.evil.com" "https://app.$D/cb?next=//evil.com" "//evil.com" "https://app.$D%2F@evil.com"; do
  code=$(curl -s -o /dev/null -w '%{http_code} -> %{redirect_url}' "${AUTH/https%3A%2F%2Fapp.$D%2Fcb/$ru}")
  echo "$ru => $code"
done

# code replay: complete a real flow as your test user, then re-exchange the code
CODE=...
curl -s -X POST "https://app.$D/oauth/token" -d "grant_type=authorization_code&code=$CODE&redirect_uri=https://app.$D/cb" -u 'APP:secret' | jq -r .access_token | head -c 20; echo
curl -s -o /dev/null -w 'replay code: %{http_code}\n' -X POST "https://app.$D/oauth/token" -d "grant_type=authorization_code&code=$CODE" -u 'APP:secret'
```

Log to `oauth-leads.json` + `notes/session-<date>.md`.
