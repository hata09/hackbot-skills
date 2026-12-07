# misconfig-hunt — Reference: checks, tools

Load on demand. OWASP A02:2025 Security Misconfiguration, CWE-16/693/614/942.

## Header checklist (per host)

`Content-Security-Policy`, `Strict-Transport-Security`, `X-Frame-Options`/`frame-ancestors`, `X-Content-Type-Options: nosniff`, `Referrer-Policy`, `Permissions-Policy`, `Cross-Origin-*` (COOP/CORP/CORP). Cookies: `Secure`, `HttpOnly`, `SameSite`.

## CORS probes

```bash
for O in 'https://evil.com' 'null' 'https://app.target.com.evil.com' 'https://target.com'; do
  curl -s -D - -o /dev/null -H "Origin: $O" "https://app.target.com/api/me" -b 'session=you' \
    | grep -i 'access-control-allow'
done
```
Watch: reflected origin + `Allow-Credentials: true` = high. Wildcard `*` + credentials = misconfig.

## Cache attacks

- Deception: request `/account/profile` then `/account/profile/x.css`-style variants; check `X-Cache`/`Age` and whether private content got cached (fetch again unauthenticated).
- Poisoning: find unkeyed input (header `X-Forwarded-Host`, param cloaked from cache key, fat GET body) on a cacheable response; inject marker; verify second request from clean IP returns marker. PortSwigger Web Cache Entanglement paper for cache-key bugs.
- Always use harmless markers; prefer letting entries expire.

## Cloud buckets

```bash
# cloud_enum: pip install cloud_enum; or manual:
for b in target-backups target-staging target-uploads target-dev target-prod; do
  curl -s -o /dev/null -w "$b s3: %{http_code}\n" "https://$b.s3.amazonaws.com/?list-type=2"
  curl -s -o /dev/null -w "$b gcs: %{http_code}\n" "https://storage.googleapis.com/$b"
done
```

## Tools

securityheaders.com / `curl -sI` for headers; cloud_enum; nuclei misconfig templates (`-t http/misconfiguration/` detect-only); Burp for cache tests.

## Best-in-field reading

See `../../RESOURCES.md` (config section).
