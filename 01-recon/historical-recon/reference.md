# historical-recon — Tool reference

Prerequisites, installation and usage for archive-mining tools. Load on demand.

## Global prerequisites

- Linux/macOS shell, `curl`, `jq`, `grep`/`ripgrep` (`rg`), Go `>= 1.22`, Python 3 + pip (for waymore).
- No API keys required for gau / waybackurls / urlfinder / Common Crawl index. AlienVault OTX API key optional (`OTX_API_KEY`) for higher limits.

## Tool table

| Tool | Sources covered | Install | Key usage |
|---|---|---|---|
| gau (v2) | Wayback Machine, Common Crawl, AlienVault OTX, URLScan | `go install github.com/lc/gau/v2/cmd/gau@latest` | `gau target.com --subs --o gau.txt`; filters: `--fc 404`, `--mc 200`, `--fe png,css` (exclude), `--from 2015 --to 2020` |
| waybackurls | Wayback Machine only (fast, streaming) | `go install github.com/tomnomnom/waybackurls@latest` | `cat domains.txt \| waybackurls > wayback.txt` |
| urlfinder | ProjectDiscovery multi-source (Wayback, OTX, Common Crawl, URLScan...) | `go install -v github.com/projectdiscovery/urlfinder/cmd/urlfinder@latest` | `urlfinder -d target.com -all -o urlfinder.txt` |
| waymore | Deep Wayback: URLs + optionally downloads archived response bodies | `pip install waymore` (or clone `khast3x/waymore`) | `waymore -i target.com -mode U -o waymore-urls.txt`; bodies: `-mode B` (heavy — use sparingly) |
| Common Crawl index API | index.commoncrawl.org per-crawl indexes | none (HTTP) | `curl -s "https://index.commoncrawl.org/CC-MAIN-2025-30-index?url=*.target.com/*&output=json" \| jq -r '.url'` (paginate with `&matchType=domain`) |
| AlienVault OTX | OTX passive DNS + URL pulses | `pip install otx-python-sdk` or raw API | `curl -s "https://otx.alienvault.com/api/v1/indicators/domain/target.com/url_list?limit=500" \| jq -r '.results[].url'` |

## Practical notes

- **Dedupe/merge**: `cat gau.txt wayback.txt urlfinder.txt | tr '[:upper:]' '[:lower:]' | sort -u > archived-urls.txt`. Hostnames only need lowercasing; keep full URLs otherwise intact.
- **Scope filter** (example for `*.target.com` + `target.com`):
  ```bash
  grep -E '^https?://([^/]+\.)?target\.com(/|$)' archived-urls.txt > archived-urls-inscope.txt
  ```
- **Interesting extensions** (`gf`-style patterns or grep):
  ```bash
  grep -Ei '\.(bak|old|zip|tar|gz|sql|db|env|config|conf|ini|yml|yaml|json|xml|log|swp|~)$' archived-urls-inscope.txt
  grep -Ei '/(admin|backup|debug|test|staging|old|temp|\.git|\.svn)/' archived-urls-inscope.txt
  ```
- **Param extraction**:
  ```bash
  grep -oE '\?[^#]+' archived-urls-inscope.txt | tr '&' '\n' | sed 's/^[?]*//; s/=.*//' | sort -u > archived-params.txt
  ```
- **JS extraction**: `grep -Ei '\.js($|\?)' archived-urls-inscope.txt | sort -u > archived-js.txt`
- **Rate limits**: Common Crawl asks for a descriptive User-Agent and polite pacing; wayback CDX API (`web.archive.org/cdx/search/cdx?url=...&output=json`) also rate-limits — sleep 1-2s between calls if scripting it.

## Diffing archive vs live (high-value step)

```bash
# hosts/URLs in archives but not in the live crawl
comm -23 <(sed 's/?.*//' archived-urls-inscope.txt | sort -u) \
         <(sed 's/?.*//' live-urls.txt | sort -u) > archived-not-live.txt
```

`archived-not-live.txt` is often the best lead list: endpoints removed from navigation but still deployed.

## Best-in-field reading

See `../RESOURCES.md` for the curated list of top researchers and resources for this discipline (learn the methodology, not the hype).
