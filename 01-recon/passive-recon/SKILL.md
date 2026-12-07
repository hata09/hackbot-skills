---
name: passive-recon
description: 100% passive footprinting of a root domain for a bug bounty program (OSINT, certificate transparency, public DNS, ASN, search engines) — no packets are ever sent to the target. Use at the very start of a session, right after scope-guard, when the task mentions "passive recon", "footprinting", "OSINT" or "map the organization".
---

# passive-recon — Passive footprinting of the root domain

- **What**: from a single root domain `D`, gather all public footprint without sending any traffic to the target — CT certificates, public DNS, ASN/IP ranges, light OSINT, related domains.
- **Tools**: subfinder (passive), `amass intel -passive`, crt.sh, whois, dnsx (public resolvers only), search engines; optional Shodan/Censys keys. Install/usage: `reference.md`.
- **Output**: `outputs/recon/<D>/passive-recon.md` + `passive-recon.json` + `ct-subdomains.txt`, plus a `notes/` entry.

## Scope guard

Load `scope-guard` rules first; refuse if `D` is not explicitly in scope. Strictly passive: only third-party services (crt.sh, public resolvers, search engines) may be queried — never the target's hosts.

## Run

1. Log `D` in `notes/session-<date>.md`; `mkdir -p outputs/recon/<D>/`.
2. CT: crt.sh `%.D` → unique SANs → `ct-subdomains.txt`.
3. `whois D` + dnsx A/NS/MX/TXT on `D` via public resolvers.
4. ASN / IP ranges from root IPs via read-only sources (bgp.he.net, Team Cymru).
5. Light OSINT dorks (`site:D`, `"@D"`, `filetype:pdf D`, `site:github.com D`) — log each dork used.
6. `subfinder -d D -silent` + `amass intel -passive -d D`; merge with CT list (no resolution, no probing).
7. Write the report + JSON; rank the most promising findings in a **Leads** section.

**Feeds**: `subdomain-discovery` (consumes `ct-subdomains.txt`, `passive-recon.json`).
