---
name: js-analysis
description: Analyze JavaScript of in-scope web apps to extract hidden endpoints, parameters, API routes, secrets/API keys and dangerous DOM sinks; produce ready-to-run curl commands. Use when the task mentions "JS analysis", "JavaScript recon", "find endpoints in JS", "secrets in JS", "LinkFinder", "DOM sinks".
---

# js-analysis — JavaScript analysis for endpoints, params and secrets

- **What**: collect all JS served by in-scope hosts (live + archived) and statically extract endpoints, params, API routes, hardcoded secrets and DOM sinks; emit ready-to-run curl commands.
- **Tools**: subjs, katana, httpx (fetch), archived JS from `historical-recon`; LinkFinder/xnLinkFinder for endpoints+params; secrets delegated to sub-skill `js-secret-hunt`. Install/usage: `reference.md`.
- **Output**: `outputs/recon/<D>/` — `js-files.txt`, `js-endpoints.txt`, `js-params.txt`, `js-secrets.txt` (redacted only), `js-analysis.md` (with curl block), `js-analysis.json`, plus a `notes/` entry.

## Scope guard

Load `scope-guard` first; only explicitly in-scope hosts. Fetching live JS is active recon — respect rate limits. Never write raw secret values to outputs or notes.

## Run

1. Inputs: `live-hosts.txt`, `archived-js.txt`.
2. Collect live JS (subjs / katana `-js-crawl -jc`) + archived → `js-files.txt` (deduped).
3. Download bodies to a scratch dir outside the repo (modest threads).
4. xnLinkFinder/LinkFinder per file → `js-endpoints.txt`, `js-params.txt`; grep `fetch(`/`axios` and `/api/`-style paths.
5. Secrets → delegate to `js-secret-hunt` (output stays redacted).
6. Grep DOM sinks (`innerHTML`, `document.write`, `eval(`, `location.hash`, `postMessage`) → candidates for `xss/dom-xss`.
7. Build curl commands for top endpoints; rank **Leads** in the report + JSON.

**Feeds**: `02-enumeration/param-mining`, `02-enumeration/api-enumeration` (endpoints/params), `disclosure/info-leak` (secret types), `xss/dom-xss` (sinks).
