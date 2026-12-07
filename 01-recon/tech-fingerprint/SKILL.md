---
name: tech-fingerprint
description: Identify the technology stack, versions, WAF/CDN, security headers and cookies of in-scope live hosts, and map them to known CVEs/misconfigurations. Use when the task mentions "tech stack", "fingerprint", "whatweb", "wappalyzer", "WAF detection", "outdated component", "security headers".
---

# tech-fingerprint — Technology and misconfiguration fingerprinting

- **What**: per live in-scope host, determine web server, framework/CMS, versions, WAF/CDN, security headers and cookie flags, then map components to known CVEs — detection only, no exploitation.
- **Tools**: `httpx -tech-detect`, whatweb, webanalyze/wappalyzer, nuclei tech/waf templates (detect-only), favicon md5 → Shodan. Install/usage: `reference.md`.
- **Output**: `outputs/recon/<D>/` — `tech-raw.json`, `tech-fingerprint.md` (per-host table + **Leads**), `tech-fingerprint.json`, plus a `notes/` entry.

## Scope guard

Load `scope-guard` first; in-scope hosts only. Few requests per host, respect rate limits; if the policy forbids active scanning, use only headers/data already collected.

## Run

1. Input: `live-hosts.txt`.
2. `httpx -l live-hosts.txt -tech-detect -web-server -status-code -title -json -o tech-raw.json`.
3. Deep pass on interesting hosts (admin, odd ports): `whatweb -a 3 <url>`, `wappalyzer <url>`.
4. Headers + cookies via `curl -sI`: CSP, HSTS, X-Frame-Options, X-Content-Type-Options, Referrer-Policy, Permissions-Policy, COOP/CORP, `Set-Cookie` flags.
5. WAF/CDN via headers (`cf-ray`, `x-amz-cf-id`...), detect-only nuclei templates, favicon hash.
6. Map each component+version → CVEs (NVD / GitHub advisories); record CVE ids.
7. Rank **Leads** (outdated components, missing headers on sensitive hosts, WAF noted for later bypass planning).

**Feeds**: `03-vulnerabilities/config/misconfig-hunt` (headers/cookies), all `03-vulnerabilities/*` (component/CVE targeting).
