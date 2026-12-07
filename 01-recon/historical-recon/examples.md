# historical-recon — Examples

Authorized target: `target.com` (`*.target.com` in scope). Inputs from `subdomain-discovery`: `outputs/recon/target.com/subdomains-resolved.txt`.

## Example 1 — Standard archive harvest

```bash
D=target.com
OUT=outputs/recon/$D
cut -d' ' -f1 $OUT/subdomains-resolved.txt | sed 's/^www\.//' | sort -u > $OUT/domains.txt

gau --subs $(cat $OUT/domains.txt | tr '\n' ' ') -o $OUT/gau.txt
cat $OUT/domains.txt | waybackurls > $OUT/wayback.txt
urlfinder -dL $OUT/domains.txt -all -o $OUT/urlfinder.txt 2>/dev/null || urlfinder -d $D -all -o $OUT/urlfinder.txt

cat $OUT/gau.txt $OUT/wayback.txt $OUT/urlfinder.txt 2>/dev/null \
  | tr '[:upper:]' '[:lower:]' | sort -u > $OUT/archived-urls.txt
wc -l $OUT/archived-urls.txt
```

## Example 2 — Scope filter, interest filter, params, JS

```bash
# keep only in-scope hosts
grep -E "^https?://([^/]+\.)?$D(/|$)" $OUT/archived-urls.txt > $OUT/archived-urls-inscope.txt

# interesting files and paths
grep -Ei '\.(bak|old|zip|sql|env|json|xml|yml|log|config)$|/(\.git|admin|backup|debug)/' \
  $OUT/archived-urls-inscope.txt | sort -u > $OUT/archived-urls-filtered.txt

# params and js
grep -oE '\?[^#]+' $OUT/archived-urls-inscope.txt | tr '&' '\n' \
  | sed 's/^[?]*//; s/=.*//' | sort -u > $OUT/archived-params.txt
grep -Ei '\.js($|\?)' $OUT/archived-urls-inscope.txt | sort -u > $OUT/archived-js.txt
```

## Example 3 — Common Crawl one-liner for a single host

```bash
curl -s "https://index.commoncrawl.org/CC-MAIN-2025-30-index?url=app.target.com/*&output=json&filter=status:200" \
  | jq -r '.url' >> $OUT/archived-urls.txt
```

## Example 4 — Leads JSON skeleton

```json
{
  "domain": "target.com",
  "total_archived": 18234,
  "inscope": 15102,
  "filtered": 342,
  "params": ["id", "token", "redirect", "debug", "file"],
  "js_files": 512,
  "leads": [
    "https://app.target.com/old-api/v1/users (archived, absent from live crawl)",
    "param 'debug' seen historically on /reports — test for debug mode",
    "https://static.target.com/backup.zip (archived backup file)"
  ]
}
```

Write the full narrative in `historical-recon.md` and log the run in `notes/session-<date>.md`.
