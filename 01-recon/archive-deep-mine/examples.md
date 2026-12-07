# archive-deep-mine — Examples

Inputs from `historical-recon`: `outputs/recon/target.com/archived-urls-inscope.txt` and a live URL list.

## Example 1 — waymore URL + body harvest

```bash
D=target.com
OUT=outputs/recon/$D

waymore -i $D -mode U -o /tmp/waymore-urls.txt
# bodies, filtered and capped (passive: fetched from web.archive.org, not the target)
waymore -i $D -mode B -x -limit 2000 -o /tmp/waymore-bodies/ 2>/dev/null

grep -rhoE 'https?://[^"'\'' ]+' /tmp/waymore-bodies/ 2>/dev/null | sort -u >> $OUT/archived-urls.txt
grep -riE 'api[_-]?key|secret|password|TODO' /tmp/waymore-bodies/ 2>/dev/null \
  | sed -E 's/(.{8}).{8,}/\1REDACTED/' | sort -u > $OUT/archived-body-hits.txt
```

## Example 2 — Common Crawl sweep across recent indexes

```bash
UA="hackbot-recon-research contact: researcher@example.com"
for idx in CC-MAIN-2025-30 CC-MAIN-2025-21 CC-MAIN-2025-13; do
  curl -s -A "$UA" "https://index.commoncrawl.org/${idx}-index?url=*.$D/*&output=json&matchType=domain" \
    | jq -r '.url' >> $OUT/archived-urls.txt
  sleep 2
done
sort -u $OUT/archived-urls.txt -o $OUT/archived-urls.txt
```

## Example 3 — Archive vs live diff (the payoff)

```bash
# live URL list from a crawler run (katana) — or approximate with live host roots + archived paths
httpx -l $OUT/live-hosts.txt -mc 200 -silent > /tmp/live.txt
katana -list $OUT/live-hosts.txt -silent -o /tmp/live-urls.txt 2>/dev/null || true

comm -23 <(sed 's/?.*//' $OUT/archived-urls-inscope.txt | tr '[:upper:]' '[:lower:]' | sort -u) \
         <(sed 's/?.*//' /tmp/live-urls.txt | tr '[:upper:]' '[:lower:]' | sort -u) \
         > $OUT/archived-not-live.txt
wc -l $OUT/archived-not-live.txt
head -50 $OUT/archived-not-live.txt
```

Feed `archived-not-live.txt` into the parent's **Leads** section; log sources + counts in `notes/session-<date>.md`.
