# content-discovery — Examples

Input: `outputs/recon/target.com/live-hosts.txt`. Policy allows fuzzing at 50 req/s.

## Example 1 — Cheap wins

```bash
D=target.com
OUT=outputs/enumeration/$D
mkdir -p $OUT

while read -r h; do
  for p in robots.txt sitemap.xml .git/HEAD .env .DS_Store server-status phpinfo.php; do
    code=$(curl -s -o /dev/null -w '%{http_code}' --max-time 8 "$h/$p")
    [ "$code" != "404" ] && echo "$h/$p -> $code"
  done
done < outputs/recon/$D/live-hosts.txt | tee $OUT/sensitive-hits.txt
```

## Example 2 — Fuzz + recurse

```bash
WL=/usr/share/seclists/Discovery/Web-Content/raft-medium-directories.txt

ffuf -u https://app.$D/FUZZ -w $WL -mc 200,301,302,401,403 -ac -rate 50 -t 20 \
  -o $OUT/discovered-paths.txt -of json

# extension pass
ffuf -u https://app.$D/FUZZ -w $WL -x .bak,.old,.zip,.sql,.env,.json,.yml \
  -mc 200,401,403 -ac -rate 50 -t 20 -o $OUT/discovered-ext.txt

# recursive into found dirs
feroxbuster -u https://app.$D -w $WL --depth 2 -r -o $OUT/ferox.txt

# triage
httpx -l $OUT/discovered-paths.txt -status-code -title -content-length -mc 200,401,403 \
  -json -o $OUT/triaged.json
```

## Example 3 — Leads

```bash
grep -Ei 'admin|backup|config|\.git|\.env|upload|api|debug' $OUT/sensitive-hits.txt $OUT/discovered-paths.txt | sort -u
```

Write `content-discovery.md` with counts, the rate used, and ranked **Leads**; log in `notes/session-<date>.md`.
