# js-secret-hunt — Examples

Input from `js-analysis`: downloaded JS bodies in `/tmp/js-target.com/`.

## Example 1 — Batch SecretFinder + redacted output

```bash
D=target.com
OUT=outputs/recon/$D
REDACT='s/((AKIA|ghp_|gho_|xox|eyJ|sk-|api[_-]?key|secret|token|password).{0,6}).*/\1REDACTED/I'

find /tmp/js-$D -type f -name '*.js' | while read -r f; do
  python3 SecretFinder.py -i "$f" -o cli 2>/dev/null \
    | sed -E "$REDACT" | sed "s|^|$f |"
done | sort -u > $OUT/js-secrets.txt

wc -l $OUT/js-secrets.txt
cut -d'|' -f2- $OUT/js-secrets.txt | sort | uniq -c | sort -rn | head
```

## Example 2 — rg sweep for missed patterns

```bash
rg -hoE 'AKIA[0-9A-Z]{16}|ghp_[A-Za-z0-9]{36}|eyJ[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}' \
  /tmp/js-$D -g '*.js' 2>/dev/null | sed -E 's/.{8}$/REDACTED/' | sort -u >> $OUT/js-secrets.txt
```

## Example 3 — TruffleHog corpus pass (entropy)

```bash
trufflehog filesystem /tmp/js-$D --no-verification --json 2>/dev/null \
  | jq -r '[.Raw // .raw, .DetectorName, .SourceName] | @tsv' \
  | sed -E 's/\t[^\t]{8,}$/\tREDACTED/' | sort -u >> $OUT/js-secrets.txt
```

## Example 4 — Report shape (js-analysis.md / js-analysis.json)

```markdown
## Secrets found (all values redacted)
- 2 × AWS access key pattern (`AKIA…REDACTED`) in `/static/js/vendor-metrics.js`
- 1 × JWT pattern in archived bundle `app.old.js`
- 3 × generic `api_key = "…REDACTED"` assignments

→ handed to `disclosure/info-leak` for validation; no raw values stored anywhere.
```

Log the run (files scanned, counts by type) in `notes/session-<date>.md`.
