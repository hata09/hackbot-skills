# info-leak — Examples

Target `app.target.com` in scope.

## Example 1 — Source maps + VCS dirs

```bash
D=target.com
OUT=outputs/vulns/$D

# every JS file -> try .map
while read -r js; do
  map="${js}.map"
  code=$(curl -s -o /dev/null -w '%{http_code}' --max-time 8 "$map")
  [ "$code" = "200" ] && echo "MAP EXPOSED: $map"
done < outputs/recon/$D/js-files.txt | tee $OUT/sourcemaps.txt

# VCS
for p in .git/HEAD .svn/entries .hg/store/00manifest.i; do
  code=$(curl -s -o /dev/null -w '%{http_code}' "https://app.$D/$p")
  echo "/$p -> $code"
done
# if /.git/HEAD is 200: git-dumper https://app.$D/.git /tmp/gitdump (then grep history, redact)
```

## Example 2 — Error-based disclosure + secrets triage

```bash
# trigger errors, collect traces
curl -s "https://app.$D/api/search?q='" | grep -iE 'traceback|exception|at .*\.(py|js|java)|/home/|/var/www' | head -5
# triage secrets from recon (already redacted by js-secret-hunt)
cut -d'|' -f2- outputs/recon/$D/js-secrets.txt | sort | uniq -c | sort -rn | head
```

## Example 3 — Lead entry

```json
{ "class": "source-map", "location": "https://app.target.com/static/app.js.map",
  "detail": "exposed map contains original TS sources incl. internal API hostnames",
  "proof": "map fetched and parsed (200, valid JSON)", "severity_hint": "medium-high" }
```

Log to `infoleak-leads.json` + `notes/session-<date>.md`.
