# js-analysis — Examples

Authorized target: `target.com`. Inputs: `outputs/recon/target.com/live-hosts.txt` and `archived-js.txt`.

## Example 1 — Collect JS (live + archived)

```bash
D=target.com
OUT=outputs/recon/$D
SCRATCH=/tmp/js-$D
mkdir -p $SCRATCH

# live JS via subjs on each live host (rate-limited loop)
while read -r url; do subjs -url "$url"; done < $OUT/live-hosts.txt | sort -u > $OUT/js-live.txt

# archived JS from historical-recon
cp $OUT/archived-js.txt $OUT/js-archived.txt 2>/dev/null || true

cat $OUT/js-live.txt $OUT/js-archived.txt 2>/dev/null | tr '[:upper:]' '[:lower:]' | sort -u > $OUT/js-files.txt
wc -l $OUT/js-files.txt
```

## Example 2 — Download and extract

```bash
# download live JS bodies into scratch (modest threads)
httpx -l $OUT/js-files.txt -mc 200 -threads 20 -timeout 10 -download -dd $SCRATCH

# endpoints + params via xnLinkFinder on downloaded files
find $SCRATCH -type f -name '*.js' | while read -r f; do
  python3 xnLinkFinder.py -i "$f" -o cli 2>/dev/null
done | sort -u > $OUT/js-endpoints-raw.txt

# split endpoints vs params
grep -E '^/' $OUT/js-endpoints-raw.txt | sort -u > $OUT/js-endpoints.txt
grep -E '^[a-zA-Z_][a-zA-Z0-9_.-]*$' $OUT/js-endpoints-raw.txt | sort -u > $OUT/js-params.txt
```

## Example 3 — Secrets (redacted) and DOM sinks

```bash
find $SCRATCH -type f -name '*.js' | while read -r f; do
  python3 SecretFinder.py -i "$f" -o cli 2>/dev/null | sed -E 's/(.{8}).{8,}(.*)/\1REDACTED\2/'
done | sort -u > $OUT/js-secrets.txt

rg -hoE 'innerHTML|document\.write|eval\(|location\.hash' $SCRATCH -g '*.js' | sort | uniq -c | sort -rn >> $OUT/js-analysis-notes.txt
```

## Example 4 — Ready-to-run curl block for the report

```bash
# turn top endpoints on app.target.com into curl commands
while read -r ep; do
  echo "curl -s -i \"https://app.target.com${ep}\" -H 'Accept: application/json'"
done < <(head -30 $OUT/js-endpoints.txt) >> $OUT/js-analysis.md
```

Record counts, files processed and leads in `js-analysis.md` / `js-analysis.json`, and log the run in `notes/session-<date>.md`.
