# subdomain-bruteforce — Examples

Precondition (logged by `subdomain-discovery`): `target.com` in scope, active brute force allowed, rate limit 100 req/s.

## Example 1 — Base wordlist brute force

```bash
D=target.com
OUT=outputs/recon/$D

# normalize wordlist
tr '[:upper:]' '[:lower:]' < ~/wordlists/dns-Jhaddix.txt | sed 's/\.$//' | sort -u > /tmp/wl.txt

# wildcard check first
for i in 1 2 3; do echo "zz$i$RANDOM.$D" | dnsx -resp-only -a; done | tee /tmp/wildcard.txt

# brute force with public resolvers, wildcard-aware
shuffledns -d $D -w /tmp/wl.txt -r ~/resolvers.txt -threads 40 -timeout 5 \
  -o $OUT/brute-base.txt
wc -l $OUT/brute-base.txt
```

## Example 2 — Permutation pass on found subs

```bash
# generate permutations from what already resolved
cat $OUT/subdomains-resolved.txt | awk '{print $1}' | alterx -o /tmp/perms.txt 2>/dev/null \
  || cat $OUT/subdomains-resolved.txt | awk '{print $1}' | dnsgen > /tmp/perms.txt

puredns bruteforce /tmp/perms.txt $D -r ~/resolvers.txt -w $OUT/brute-perms.txt

# merge + wildcard filter + dedupe into the resolved list
cat $OUT/subdomains-resolved.txt $OUT/brute-base.txt $OUT/brute-perms.txt \
  | grep -vFf <(grep -oE '[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+' /tmp/wildcard.txt) - \
  2>/dev/null | sort -u > $OUT/subdomains-resolved.txt
```

## Example 3 — Hand back to the parent skill

```bash
# parent step 6: liveness probe on the merged list
httpx -l $OUT/subdomains-resolved.txt -status-code -title -tech-detect \
  -follow-redirects -threads 50 -timeout 10 -o $OUT/live-hosts.txt -json -o $OUT/live-hosts.json

# takeover check on resolved CNAMEs
subzy run --targets $OUT/subdomains-resolved.txt 2>/dev/null | tee -a notes/session-$(date +%F).md
```

Log wordlist sizes, counts per phase and the rate used in `notes/session-<date>.md`.
