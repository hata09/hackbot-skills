# subdomain-discovery — Examples

Authorized target: `target.com`, wildcard `*.target.com` in scope, active recon allowed with moderate rate limits.

## Example 1 — Full pipeline

```bash
D=target.com
OUT=outputs/recon/$D
mkdir -p $OUT

# Passive
subfinder -d $D -silent -all -o $OUT/subfinder.txt
amass enum -passive -d $D -o $OUT/amass.txt
assetfinder --subs-only $D > $OUT/assetfinder.txt
curl -s "https://crt.sh/?q=%25.$D&output=json" | jq -r '.[].name_value' | tr ',' '\n' | sort -u > $OUT/ct.txt

# Merge candidates
cat $OUT/subfinder.txt $OUT/amass.txt $OUT/assetfinder.txt $OUT/ct.txt \
  | tr '[:upper:]' '[:lower:]' | sort -u > $OUT/subdomains-all.txt
wc -l $OUT/subdomains-all.txt

# Wildcard check
for i in 1 2 3; do echo "rand$i$D$RANDOM.$D" | dnsx -resp-only -a; done

# Active resolution
dnsx -l $OUT/subdomains-all.txt -resp-only -a -aaaa -cname -o $OUT/subdomains-resolved.txt

# Brute force (only because policy allows it here)
shuffledns -d $D -w ~/wordlists/dns-Jhaddix.txt -r ~/resolvers.txt -threads 40 \
  -o $OUT/brute-resolved.txt
cat $OUT/subdomains-resolved.txt $OUT/brute-resolved.txt | sort -u > $OUT/subdomains-resolved.txt

# Liveness
httpx -l $OUT/subdomains-resolved.txt -status-code -title -web-server -tech-detect \
  -follow-redirects -threads 50 -timeout 10 -o $OUT/live-hosts.txt -json -o $OUT/live-hosts.json
```

## Example 2 — Passive-only program

Stop after the merge step; skip dnsx/shuffledns/httpx against target names, and record in `subdomain-discovery.md`:

> "Program policy is passive-only: DNS resolution and HTTP probing were not performed. `subdomains-all.txt` contains N candidates awaiting an active window."

## Example 3 — Reading the leads

From `live-hosts.json`, flag for the report:

```bash
jq -r 'select(.status_code==200) | "\(.url)  [\(.title)]"' $OUT/live-hosts.json | grep -Ei 'admin|dev|staging|api|portal|internal|test'
jq -r 'select(.status_code==401 or .status_code==403) | .url' $OUT/live-hosts.json
```

Write the ranked **Leads** section in `subdomain-discovery.md` and append the run summary to `notes/session-<date>.md`.
