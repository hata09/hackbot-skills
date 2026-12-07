# js-analysis — Tool reference

Prerequisites, installation and usage for JS collection/analysis tools. Load on demand.

## Global prerequisites

- Linux/macOS shell, Go `>= 1.22`, Python 3 + pip, `jq`, `ripgrep` (`rg`), `curl`.
- A scratch directory outside the repo (session scratchpad or `/tmp/js-<domain>/`) for downloaded JS bodies — never commit downloaded bundles to the repo.

## Tool table

| Tool | Purpose | Install | Key usage |
|---|---|---|---|
| subjs | Extract JS URLs from live pages | `go install github.com/lc/subjs@latest` | `subjs -url https://app.target.com \| sort -u` |
| katana | Crawl in-scope hosts, collect JS/URLs/forms | `go install -v github.com/projectdiscovery/katana/cmd/katana@latest` | `katana -u https://app.target.com -js-crawl -jc -d 3 -o katana.txt` (scope: use `-cs`/scope flags or filter after) |
| gau / waybackurls / urlfinder | Archived JS URLs | see `historical-recon/reference.md` | `gau target.com --fe js` / `waybackurls \| grep -Ei '\.js($|\?)'` |
| httpx | Bulk-fetch/verify JS URLs | `go install -v github.com/projectdiscovery/httpx/cmd/httpx@latest` | `httpx -l js-files.txt -mc 200 -ct -silent`; download: `httpx -l js-files.txt -download -dd /tmp/js-target` |
| LinkFinder | Regex-extract endpoints/params from JS | `git clone https://github.com/GerbenJavado/LinkFinder.git && pip install -r LinkFinder/requirements.txt` | `python3 LinkFinder.py -i app.js -o cli` or `-i https://host/app.js` |
| xnLinkFinder | LinkFinder fork with more patterns + wordlist/secret output | `git clone https://github.com/xnl-h4ck3r/xnLinkFinder.git && pip3 install -r xnLinkFinder/requirements.txt` | `python3 xnLinkFinder.py -i app.js -o cli`; `-w` custom wordlist, `-b` burp output |
| SecretFinder | Secret/API-key patterns in JS | `git clone https://github.com/m4ll0k/SecretFinder.git && pip3 install -r SecretFinder/requirements.txt` | `python3 SecretFinder.py -i app.js -o cli` or `-i https://host/app.js -o cli` |
| js-beautify | De-minify JS for manual review | `pip install jsbeautifier` | `js-beautify app.js > app.pretty.js` |
| TruffleHog (optional) | Entropy-based secret detection on JS corpus | `pip install trufflehog` or binary release | `trufflehog filesystem /tmp/js-target --no-verification --json` |

## Useful grep/rg patterns (manual passes)

```bash
# API-ish paths
rg -oE '["'\'']/(api|v[0-9]+|graphql|rest|internal)[^"'\'' ]*' app.js | sort -u

# fetch/axios targets
rg -oE '(fetch|axios\.(get|post|put|delete))\([^)]{0,120}' app.js

# secrets (always redact before saving!)
rg -oE 'AKIA[0-9A-Z]{16}|ghp_[A-Za-z0-9]{36}|xox[bap]-[A-Za-z0-9-]+|eyJ[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}|-----BEGIN [A-Z ]*PRIVATE KEY-----' app.js

# DOM sinks + sources
rg -nE 'innerHTML|outerHTML|document\.write|eval\(|new Function|insertAdjacentHTML' app.js
rg -nE 'location\.(hash|search|href)|URLSearchParams|postMessage' app.js
```

## Practical notes

- **Minified bundles are huge**: prefer LinkFinder/xnLinkFinder/rg over full manual reads; use js-beautify only on files < ~2 MB or specific chunks.
- **Relative endpoints**: LinkFinder returns relative paths (`/api/v1/users`); resolve them against the host that served the JS file when building curl commands.
- **Batch mode**: loop over files, aggregate with `sort -u`; log per-file counts in `notes/` so files are not re-processed.
- **Secret handling**: pipe SecretFinder/rg output through a redactor, e.g. keep only `match | file | line` with the matched value replaced by `REDACTED`. Never paste raw tokens/keys into `outputs/` or `notes/`.
- **Rate limits**: when downloading many JS files from live hosts, keep `-threads` modest (10-25) and honor the program's rate limit; prefer archived JS (passive) when available.

## Best-in-field reading

See `../RESOURCES.md` for the curated list of top researchers and resources for this discipline (learn the methodology, not the hype).
