---
name: historical-recon
description: Mine web archives (Wayback Machine, Common Crawl, AlienVault OTX, URLScan) for what in-scope hosts have forgotten — old endpoints, legacy APIs, hidden admin panels, historical parameters. Use when the task mentions "wayback", "archived URLs", "historical endpoints", "old params" or "URL mining".
---

# historical-recon

Bugs hide in forgotten places: an admin login archived in 2018 that is still reachable, a legacy API removed from the navigation but still deployed, a `debug` parameter that used to exist. Archives remember what the site forgot. The payoff comes from the diff — endpoints present in archives but absent from the live crawl — and from archived parameters and response bodies (developer comments, extra params) that the current app no longer exposes.

## Scope guard

Load `scope-guard` first; mine archives only for explicitly in-scope hosts. Archive queries are passive (you talk to archive.org/Common Crawl/OTX, never the target). Probing any URL found later still requires policy compliance and rate-limit respect; never test out-of-scope hosts that show up in archives.

## Run

1. Inputs: `live-hosts.txt` / `subdomains-resolved.txt` from `subdomain-discovery`.
2. gau + waybackurls + urlfinder per in-scope domain → merge/lowercase/dedupe → `archived-urls.txt`.
3. Keep only in-scope hosts → `archived-urls-inscope.txt`.
4. Extract the interesting tail: backup/config files (`.bak`, `.zip`, `.sql`, `.env`, `.yml`...), admin-ish paths (`/admin`, `/backup`, `/.git`, `/debug`), URLs with query strings → `archived-urls-filtered.txt`; unique param names → `archived-params.txt`; `.js` URLs → `archived-js.txt`.
5. Deep pass (archived response bodies, Common Crawl paging) → delegate to `archive-deep-mine`.
6. Diff archive vs live (`comm -23`) → `archived-not-live.txt`; rank **Leads** (lead schema: DESIGN.md) in the report + JSON.

## Outputs

Under `outputs/recon/<D>/`: `archived-urls.txt`, `archived-urls-inscope.txt`, `archived-urls-filtered.txt`, `archived-params.txt`, `archived-js.txt`, `historical-recon.md` (with Leads), `historical-recon.json`; append to `notes/`.

**Feeds**: `js-analysis` (`archived-js.txt`), `02-enumeration/param-mining` (`archived-params.txt`), `02-enumeration/content-discovery` (`archived-urls-filtered.txt`). Tool install/usage: `reference.md`; concrete runs: `examples.md`.
