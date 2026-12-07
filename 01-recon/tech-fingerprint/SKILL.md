---
name: tech-fingerprint
description: Fingerprint in-scope live hosts — server, framework, CMS, exact versions, WAF/CDN, favicon hashes, security headers, cookie flags — and map components to known CVEs. Use when the task mentions "tech stack", "fingerprint", "whatweb", "wappalyzer", "WAF detection", "outdated component" or "security headers".
---

# tech-fingerprint

Before any payload reaches a WAF, an attacker already knows the stack: versions leak through headers (`Server`, `X-Powered-By`), JS globals and cookies, and default favicons identify whole product classes even behind Cloudflare (query `http.favicon.hash:<md5>` on Shodan). The point of fingerprinting is not the list itself — it is the mapping: component + version → known CVEs and default credentials, and WAF/CDN presence → how later payloads must be shaped. Detection only; exploitation belongs to phase 03.

## Scope guard

Load `scope-guard` first; in-scope hosts only (input `live-hosts.txt`). Few requests per host, respect rate limits; if active scanning is forbidden, use only headers/data already collected.

## Run

1. `httpx -l live-hosts.txt -tech-detect -web-server -status-code -title -follow-redirects -json -o tech-raw.json`.
2. Deep pass on interesting hosts (admin panels, odd ports, 401/403): `whatweb -a 3 <url>`, `wappalyzer <url>`.
3. Headers + cookies via `curl -sI`: CSP, HSTS, X-Frame-Options, X-Content-Type-Options, Referrer-Policy, Permissions-Policy, COOP/CORP; `Set-Cookie` flags (Secure/HttpOnly/SameSite).
4. WAF/CDN via header signatures (`cf-ray`, `x-amz-cf-id`, akamai/fastly markers), detect-only nuclei tech/waf templates, and favicon md5 → Shodan hash lookup.
5. Map each component+version → CVEs (NVD / GitHub advisories); record CVE ids.
6. Rank **Leads** (lead schema: DESIGN.md) (outdated components with public exploits, missing headers on sensitive hosts, WAF identified for bypass planning).

## Outputs

Under `outputs/recon/<D>/`: `tech-raw.json`, `tech-fingerprint.md` (per-host table + Leads), `tech-fingerprint.json` (per-host: server, technologies+versions, waf, cdn, headers, cookies, cves, leads); append to `notes/`.

**Feeds**: `03-vulnerabilities/config/misconfig-hunt`, all `03-vulnerabilities/*` (target selection). Tool install/usage: `reference.md`; concrete runs: `examples.md`.
