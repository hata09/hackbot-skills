# tech-fingerprint — Tool reference

Prerequisites, installation and usage for fingerprinting tools. Load on demand.

## Global prerequisites

- Linux/macOS shell, Go `>= 1.22`, `curl`, `jq`, `md5sum`, Python 3 + pip.
- Optional: Shodan API key for favicon-hash lookups (`SHODAN_API_KEY`).

## Tool table

| Tool | Purpose | Install | Key usage |
|---|---|---|---|
| httpx `-tech-detect` | Wappalyzer-based stack detection at scale | `go install -v github.com/projectdiscovery/httpx/cmd/httpx@latest` | `httpx -l live-hosts.txt -tech-detect -web-server -status-code -title -json -o tech-raw.json` |
| whatweb | Aggressive fingerprinting incl. versions, plugins | `apt install whatweb` (or `git clone https://github.com/urbanadventurer/WhatWeb.git`) | `whatweb -a 3 https://app.target.com` (`-a 1` passive, `-a 3` aggressive) |
| wappalyzer CLI | Node-based Wappalyzer detection | `npm install -g wappalyzer` (or use `webanalyze`: `go install -v github.com/rverton/webanalyze/cmd/webanalyze@latest`) | `wappalyzer https://app.target.com` / `webanalyze -hosts live-hosts.txt -output json` |
| nuclei (detect-only) | Technology + WAF + exposure templates | `go install -v github.com/projectdiscovery/nuclei/v3/cmd/nuclei@latest` | `nuclei -l live-hosts.txt -t http/technologies/ -t http/waf/ -severity info,low -o waf-tech.txt` — **detection templates only, no exploits** |
| OFAVO / favicon md5 | Identify default panels via favicon hash | `git clone https://github.com/pielco11/fav-up.git` or manual: `curl -s <url>/favicon.ico \| md5sum` | compare md5 with Shodan: `shodan search "http.favicon.hash:<md5>"` (needs API key) |
| curl (manual headers) | Security headers + cookies | built-in | `curl -sI https://app.target.com` ; `curl -s -D - -o /dev/null https://app.target.com` |

## Security headers checklist (manual pass)

Check presence and value of: `Content-Security-Policy`, `Strict-Transport-Security`, `X-Frame-Options`, `X-Content-Type-Options`, `Referrer-Policy`, `Permissions-Policy`, `Cross-Origin-Opener-Policy`, `Cross-Origin-Resource-Policy`, and `Set-Cookie` attributes (`Secure`, `HttpOnly`, `SameSite`). Missing/misconfigured ones on auth or data-handling hosts are leads for `config/misconfig-hunt`.

```bash
for h in $(cat live-hosts.txt); do
  echo "== $h"; curl -s -D - -o /dev/null --max-time 10 "$h" \
    | grep -Ei '^(server|x-powered-by|content-security-policy|strict-transport-security|x-frame-options|x-content-type-options|set-cookie|cf-ray|x-cdn)';
done | tee headers-scan.txt
```

## WAF / CDN signatures

- Cloudflare: `cf-ray`, `server: cloudflare`; AWS CloudFront: `x-amz-cf-id`; Akamai: `akamai-origin-hop` / `x-akamai-*`; Fastly: `x-fastly-request-id` / `fastly-restarts`.
- Error-page bodies (e.g. Cloudflare 1xxx errors, AWS S3 XML errors) also fingerprint the edge.
- Record WAF presence in `tech-fingerprint.json` — later skills plan bypasses (path normalization, case tricks, header injection) accordingly.

## Version → CVE mapping

For each `name + version` from tech-detect/whatweb, query NVD (`https://services.nvd.nist.gov/rest/json/cves/2.0?keywordSearch=<product>`) or GitHub Advisory / search `"<product> <version>" CVE exploit`. Record CVE ids + severity in the report; exploitation belongs to phase `03`, not here.

## Practical notes

- Keep request volume low: one GET per host for headers, plus template-based detect-only nuclei if the policy allows active scanning.
- `whatweb -a 1` is passive (headers only) — prefer it when the policy is restrictive; `-a 3` sends extra probes.
- Dedupe hosts before scanning; skip hosts already fingerprinted per `notes/`.

## Best-in-field reading

See `../RESOURCES.md` for the curated list of top researchers and resources for this discipline (learn the methodology, not the hype).
