---
name: archive-deep-mine
description: Sub-skill of historical-recon — deep archive mining (waymore response bodies, Common Crawl index paging, AlienVault OTX pagination, archive-vs-live diffing). Invoke when the standard gau/waybackurls/urlfinder pass needs to go deeper, still 100% passive.
---

# archive-deep-mine (sub-skill of `historical-recon`)

**What**: extract more URLs and archived response bodies from archives for in-scope hosts, then diff archived vs live endpoints.

**Outputs**: merged into the parent's dir `outputs/recon/<D>/` — `archived-urls.txt`, `archived-not-live.txt`, `archived-body-hits.txt`; counts logged in `notes/`.

## Scope guard

In-scope hosts only (per `scope-guard`). All fetches go to archives (archive.org, Common Crawl, OTX), never to the target — fully passive.

## Run

1. waymore URLs: `waymore -i <domain> -mode U -o waymore-urls.txt`; bodies (heavy, use sparingly): `-mode B`, then grep bodies for secrets/tokens/old endpoints.
2. Common Crawl: iterate recent `CC-MAIN-*` indexes — `curl -s "https://index.commoncrawl.org/<index>-index?url=<domain>/*&output=json&matchType=domain" | jq -r '.url'`, with a descriptive User-Agent and 1-2s sleeps.
3. OTX: `https://otx.alienvault.com/api/v1/indicators/domain/<domain>/url_list?limit=500` with pagination.
4. Merge all into `archived-urls.txt` (dedupe); keep the scope filter from `historical-recon`.
5. Diff vs live: `comm -23 <(sed 's/?.*//' archived-urls-inscope.txt | sort -u) <(sed 's/?.*//' live-urls.txt | sort -u) > archived-not-live.txt` — prime leads for `historical-recon`'s **Leads**.
6. Log sources/counts in `notes/`.

Install: `pip install waymore`; OTX key optional (`OTX_API_KEY`). Details: `historical-recon/reference.md`.
