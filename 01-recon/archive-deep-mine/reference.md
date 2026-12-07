# archive-deep-mine — Tool reference

Install/usage for deep archive mining. Load on demand. All passive: traffic goes to archives, never the target.

## Prerequisites

- Python 3 + pip, `curl`, `jq`, Go `>= 1.22` (for urlfinder if not already installed).
- Optional: AlienVault OTX API key (`OTX_API_KEY`) for higher limits.

## Tool table

| Tool | Role | Install | Key usage |
|---|---|---|---|
| waymore | Deep Wayback: URL lists + archived response bodies | `pip install waymore` (or clone github.com/khast3x/waymore) | `waymore -i target.com -mode U -o urls.txt`; bodies: `waymore -i target.com -mode B -x` (heavy, filtered) |
| Common Crawl index API | Per-crawl URL index | none (HTTP) | `curl -s "https://index.commoncrawl.org/CC-MAIN-2025-30-index?url=*.target.com/*&output=json&matchType=domain" \| jq -r '.url'` |
| Wayback CDX API | Raw wayback records (incl. status, mime) | none (HTTP) | `curl -s "https://web.archive.org/cdx/search/cdx?url=target.com/*&output=json&filter=statuscode:200&collapse=urlkey" \| jq -r '.[1:][]\|[.[1]] | .[]'` |
| OTX API | AlienVault URL pulses | `pip install otx-python-sdk` or raw curl | `curl -s "https://otx.alienvault.com/api/v1/indicators/domain/target.com/url_list?limit=500&page=1" \| jq -r '.results[].url'` |
| urlfinder | Multi-source URL harvest (ProjectDiscovery) | `go install -v github.com/projectdiscovery/urlfinder/cmd/urlfinder@latest` | `urlfinder -d target.com -all -o urlfinder.txt` |

## Practical notes

- **Politeness**: Common Crawl and the CDX API ask for a descriptive User-Agent and paced requests — sleep 1-2s between calls when scripting; never hammer archive.org.
- **waymore bodies** (`-mode B`) download archived responses — use `-x` filters (e.g. only 200s, only text/html+js) and cap with `-limit`; grep bodies for `password`, `api_key`, `token`, `TODO`, internal hostnames.
- **Diff vs live** is the high-value step:
  ```bash
  comm -23 <(sed 's/?.*//' archived-urls-inscope.txt | sort -u) \
           <(sed 's/?.*//' live-urls.txt | sort -u) > archived-not-live.txt
  ```
- Merge everything into the parent's `archived-urls.txt` (lowercase, dedupe); never re-query an archive already logged in `notes/`.

## Best-in-field reading

See `../RESOURCES.md` for the curated list of top researchers and resources for this discipline (learn the methodology, not the hype).
