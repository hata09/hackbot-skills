---
name: subdomain-discovery
description: Enumerate subdomains of an in-scope domain by combining passive sources (subfinder, amass, crt.sh, assetfinder) with active DNS resolution (dnsx) and, only where the program allows it, brute force (sub-skill subdomain-bruteforce), then probe live hosts with httpx. Use when the task mentions "subdomain enumeration", "find subdomains", "expand attack surface" or "DNS brute force".
---

# subdomain-discovery — Subdomain enumeration (passive + active)

- **What**: build the master subdomain list for `D`: passive sources → active DNS resolution → brute force (if allowed) → httpx liveness probe. This list feeds all later enumeration and vulnerability skills.
- **Tools**: subfinder, `amass enum -passive`, assetfinder, crt.sh, dnsx, httpx; brute force delegated to sub-skill `subdomain-bruteforce`. Install/usage: `reference.md`.
- **Output**: `outputs/recon/<D>/` — `subdomains-all.txt`, `subdomains-resolved.txt`, `live-hosts.txt`, `live-hosts.json`, `subdomains.json`, `subdomain-discovery.md`, plus a `notes/` entry.

## Scope guard

Load `scope-guard` first; `D` and its wildcards must be explicitly in scope. Passive phase is always allowed; active DNS/HTTP/brute force only if the policy permits and rate limits are respected — otherwise stop after the passive phase and say so in the report.

## Run

1. Log scope + allowed techniques in `notes/`; consume `passive-recon` outputs if present.
2. Passive merge (subfinder + amass + assetfinder + crt.sh), lowercase + dedupe → `subdomains-all.txt`.
3. Wildcard check: resolve 3 random labels with dnsx; record wildcard IPs.
4. Active resolution: `dnsx -l subdomains-all.txt -resp-only -a -aaaa -cname` → `subdomains-resolved.txt`.
5. Brute force only if allowed → delegate to `subdomain-bruteforce`; merge results.
6. Liveness: `httpx -l subdomains-resolved.txt -status-code -title -tech-detect -follow-redirects -json -o live-hosts.json -o live-hosts.txt`.
7. Triage hosts (admin/api/dev/staging), flag unusual status codes, rank **Leads** in the report + JSON.

**Feeds**: `historical-recon`, `js-analysis`, `tech-fingerprint`, `02-enumeration/*` (via `live-hosts.txt` / `subdomains-resolved.txt`).
