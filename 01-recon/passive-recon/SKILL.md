---
name: passive-recon
description: 100% passive footprinting of a root domain for a bug bounty program — certificate transparency, public DNS, ASN/IP ranges, light OSINT — without ever sending a packet to the target. Use at the very start of a session, right after scope-guard, when the task mentions "passive recon", "footprinting", "OSINT" or "map the organization".
---

# passive-recon

The goal is to know the organization before touching anything: who hosts them, what their certificates have already leaked, which IP ranges they own, who works there and what stack they talk about publicly. Certificate transparency logs expose subdomains and TLS services that are never linked from the main site; ASN lookups reveal cloud ranges and forgotten infrastructure; OSINT reveals technologies, internal hostnames and people. None of this requires a single packet to the target.

## Scope guard

Load `scope-guard` rules first; refuse if the root domain `D` is not explicitly in scope. Strictly passive: only third-party services (crt.sh, public resolvers, whois, search engines, public APIs) may be queried — never the target's hosts. Obey any policy restriction on OSINT sources.

## Run

1. Log `D` in `notes/session-<date>.md`; `mkdir -p outputs/recon/<D>/`.
2. Query crt.sh for `%.D`, extract unique SANs → `ct-subdomains.txt` (seeds for subdomain discovery).
3. `whois D` + A/NS/MX/TXT/SPF/DMARC via public resolvers (`dnsx`); note providers (cloud, CDN, mail).
4. From root IPs and NS, identify ASN and announced ranges via read-only sources (bgp.he.net, Team Cymru).
5. OSINT dorks, one per line in `notes/`: `site:D`, `"@D"` (corporate emails), `filetype:pdf D`, `site:github.com "D"`, `D jira/confluence/okta`.
6. `subfinder -d D -silent` and `amass intel -passive -d D`; merge with the CT list — no resolution, no probing.
7. Write `passive-recon.md` + `passive-recon.json`; rank the cross-referenced findings (cert-revealed VPN/mail hosts, S3 buckets, employees posting internal tooling) in a **Leads** section (lead schema: DESIGN.md).

## Outputs

Under `outputs/recon/<D>/`: `passive-recon.md` (report + Leads), `passive-recon.json` (`ips`, `asn`, `nameservers`, `mx`, `txt`, `cert_domains`, `related_domains`, `sources_used`), `ct-subdomains.txt`; append to `notes/`.

**Feeds**: `subdomain-discovery` (`ct-subdomains.txt`, `passive-recon.json`). Tool install/usage: `reference.md`; concrete runs: `examples.md`.
