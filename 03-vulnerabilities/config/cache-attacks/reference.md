# cache-attacks — Reference: cache behavior detection, poisoning techniques

Load on demand. Primary sources: PortSwigger Web Cache Poisoning/Deception docs + "Web Cache Entanglement" research paper (2024).

## Detect the cache

```bash
for p in / /home /static/app.js; do
  curl -s -D - -o /dev/null "https://app.target.com$p" | grep -iE 'x-cache|age|cf-cache-status|x-varnish|akamai-cache|cache-control'
done
```

## Deception pattern

`GET /account` (private, cached) → try `/account/x.css`, `/account/..;/x.css`, `/account/%2e/x.css` with auth; check `X-Cache: HIT` on the variant; then request variant WITHOUT auth → private content served = deception.

## Poisoning techniques (unkeyed inputs)

- Header: `X-Forwarded-Host: evil.com`, `X-Forwarded-For`, `X-Original-URL` — inject marker, check if cached response to others contains it.
- Parameter cloaking: find param excluded from cache key (test by varying it and watching HIT/MISS).
- Fat GET: body params on GET requests (Varnish/Cloudflare historically unkeyed).
- Cache-key disclosure via response headers (Akamai `akamai-transform` style) — PortSwigger paper.

## Rules

- Marker payloads only (e.g. `x=cachepoc123`), never real XSS on shared cache entries.
- Verify with a second request from clean session; then let expire/purge.

## Best-in-field reading

See `../../RESOURCES.md` (config section).
