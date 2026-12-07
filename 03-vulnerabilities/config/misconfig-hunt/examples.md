# misconfig-hunt — Examples

Target `app.target.com` in scope. Inputs from tech-fingerprint + enumeration.

## Example 1 — CORS probe

```bash
D=target.com
for O in 'https://evil.com' 'null'; do
  echo "== Origin: $O"
  curl -s -D - -o /dev/null -H "Origin: $O" -b 'session=you' "https://app.$D/api/me" \
    | grep -iE 'access-control-allow-(origin|credentials)'
done
# reflected origin + credentials -> confirmed CORS misconfig lead
```

## Example 2 — Cache deception check

```bash
# private page cached?
curl -s -D - -o /dev/null -b 'session=you' "https://app.$D/account" | grep -iE 'x-cache|age|cache-control'
curl -s -D - -o /dev/null -b 'session=you' "https://app.$D/account/nonexistent.css" | grep -iE 'x-cache|age'
# if 2nd shows cached entry of private content -> deception lead; then fetch unauthenticated:
curl -s "https://app.$D/account/nonexistent.css" | head -5
```

## Example 3 — Bucket + lead entry

```bash
for b in $D-backups $D-uploads; do
  curl -s "https://$b.s3.amazonaws.com/?list-type=2" | grep -q ListBucketResult && echo "PUBLIC BUCKET: $b"
done
```

```json
{ "host": "target-backups.s3.amazonaws.com", "class": "bucket",
  "detail": "public ListObjects, contains db dumps", "proof": "listing returned (redacted)",
  "severity_hint": "critical" }
```

Log to `misconfig-leads.json` + `notes/session-<date>.md`.
