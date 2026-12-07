---
name: subdomain-discovery
description: Enumerate the subdomains of an in-scope domain — passive sources first (subfinder, amass, crt.sh, assetfinder), then active DNS resolution (dnsx) and, only where the policy allows it, brute force/permutations (sub-skill subdomain-bruteforce), ending with an httpx liveness probe. Use when the task mentions "subdomain enumeration", "find subdomains", "expand attack surface" or "DNS brute force".
---

# subdomain-discovery

The attack surface is far bigger than the main site: forgotten staging apps, old VPN portals, dev instances and dangling CNAMEs live on subdomains. Passive sources surface everything that has ever been indexed or certified; brute force and permutations find what never was; DNS resolution tells what actually exists; the HTTP probe tells what is alive. Wildcard DNS must be detected first or every random name "resolves" and the results are noise. Alive hosts pointing at dead cloud services are takeover candidates — classic high-severity bugs.

## Scope guard

Load `scope-guard` first; `D` and its wildcards must be explicitly in scope. Passive enumeration is always allowed. Active resolution, brute force and HTTP probing only if the policy permits active recon, within its rate limits — otherwise stop after the passive phase and record that in the report.

## Run

1. Log scope + allowed techniques in `notes/`; consume `passive-recon` outputs if present.
2. Passive merge (subfinder, `amass enum -passive`, assetfinder, crt.sh), lowercase + dedupe → `subdomains-all.txt`.
3. Wildcard check: resolve 3 random labels with dnsx; if they all answer, record the wildcard IPs.
4. `dnsx -l subdomains-all.txt -resp-only -a -aaaa -cname` → `subdomains-resolved.txt`.
5. Brute force/permutations only if allowed → delegate to `subdomain-bruteforce`; merge.
6. `httpx -l subdomains-resolved.txt -status-code -title -tech-detect -follow-redirects -threads 50 -timeout 10 -o live-hosts.txt -json -o live-hosts.json`.
7. Triage: classify hosts (admin/api/dev/staging/auth/upload), flag unusual status codes and likely takeovers, rank **Leads** (lead schema: DESIGN.md) in the report + JSON.

## Outputs

Under `outputs/recon/<D>/`: `subdomains-all.txt`, `subdomains-resolved.txt`, `live-hosts.txt`, `live-hosts.json`, `subdomains.json` (counts, wildcard flag/ips, leads), `subdomain-discovery.md`; append to `notes/`.

**Feeds**: `historical-recon`, `js-analysis`, `tech-fingerprint`, `02-enumeration/*`. Tool install/usage: `reference.md`; concrete runs: `examples.md`.
