---
name: historical-recon
description: Mine web archives (Wayback Machine, Common Crawl, AlienVault OTX, URLScan) for forgotten URLs, old endpoints and historical parameters of in-scope hosts. Use when the task mentions "wayback", "archived URLs", "historical endpoints", "old params" or "URL mining".
---

# historical-recon — Archive mining for forgotten attack surface

- **What**: retrieve every archived URL for in-scope hosts, filter noise, and extract dead-but-maybe-alive endpoints, historical parameter names, and juicy file types (`.bak`, `.zip`, `.sql`, `.env`...).
- **Tools**: gau, waybackurls, urlfinder (all passive); deep pass delegated to sub-skill `archive-deep-mine`. Install/usage: `reference.md`.
- **Output**: `outputs/recon/<D>/` — `archived-urls.txt`, `archived-urls-inscope.txt`, `archived-urls-filtered.txt`, `archived-params.txt`, `archived-js.txt`, `historical-recon.md`, `historical-recon.json`, plus a `notes/` entry.

## Scope guard

Load `scope-guard` first; mine archives only for explicitly in-scope hosts. Archive queries are passive; probing any URL found later still requires policy compliance and rate-limit respect.

## Run

1. Inputs: `live-hosts.txt` / `subdomains-resolved.txt` from `subdomain-discovery`.
2. gau + waybackurls + urlfinder per in-scope domain → merge/lowercase/dedupe → `archived-urls.txt`.
3. Scope-filter to in-scope hosts → `archived-urls-inscope.txt`.
4. Filter interesting extensions / admin paths / query strings → `archived-urls-filtered.txt`; extract unique param names → `archived-params.txt`; JS URLs → `archived-js.txt`.
5. Optional deep pass → delegate to `archive-deep-mine`.
6. Diff archive vs live (`comm`) → endpoints absent from the live crawl; rank **Leads** in the report + JSON.

**Feeds**: `js-analysis` (`archived-js.txt`), `02-enumeration/param-mining` (`archived-params.txt`), `02-enumeration/content-discovery` (`archived-urls-filtered.txt`).
