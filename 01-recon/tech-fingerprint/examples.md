# tech-fingerprint — Examples

Authorized target: `target.com`. Input: `outputs/recon/target.com/live-hosts.txt`.

## Example 1 — Bulk fingerprint

```bash
D=target.com
OUT=outputs/recon/$D

httpx -l $OUT/live-hosts.txt -tech-detect -web-server -status-code -title \
  -follow-redirects -threads 25 -timeout 10 -json -o $OUT/tech-raw.json

# quick table of interesting stacks
jq -r '[.host, .status_code, (.web_server // ""), (.tech // [] | join(","))] | @tsv' $OUT/tech-raw.json \
  | column -t | tee $OUT/tech-table.txt
```

## Example 2 — Deep dive on a suspicious host + headers

```bash
U=https://admin.target.com
whatweb -a 3 "$U" | tee -a notes/session-$(date +%F).md
wappalyzer "$U" 2>/dev/null | tee -a notes/session-$(date +%F).md
curl -s -D - -o /dev/null --max-time 10 "$U" | grep -Ei '^(server|x-powered-by|set-cookie|content-security-policy|strict-transport-security|x-frame-options)'

# favicon hash
curl -s "$U/favicon.ico" | md5sum
```

## Example 3 — WAF/tech templates (detect-only)

```bash
nuclei -l $OUT/live-hosts.txt -t http/technologies/ -t http/waf/ \
  -severity info,low -duc -o $OUT/waf-tech.txt
```

## Example 4 — Report skeleton (tech-fingerprint.md)

```markdown
| Host | Status | Server | Stack | WAF/CDN | Notable headers |
|---|---|---|---|---|---|
| app.target.com | 200 | nginx 1.24.0 | React 18, Node.js | Cloudflare | CSP missing |
| admin.target.com | 401 | nginx | Grafana 9.5.2 | none | X-Powered-By exposed |

## Leads (ranked)
1. Grafana 9.5.2 on admin.target.com — check known CVEs (e.g. CVE-2024-9264 SQL expr) → phase 03.
2. Missing CSP on app.target.com — relevant for XSS impact.
3. Cloudflare in front of app.target.com — plan WAF-aware payloads later.
```

Write `tech-fingerprint.json` per the contract and log the run in `notes/session-<date>.md`.
