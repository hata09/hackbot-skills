---
name: js-analysis
description: Read the JavaScript of in-scope web apps as a map of the backend — hidden endpoints, parameters, internal APIs, secrets, source maps, DOM sinks — and turn them into ready-to-run curl commands. Use when the task mentions "JS analysis", "JavaScript recon", "source maps", "endpoints in JS", "secrets in JS" or "DOM sinks".
---

# js-analysis

The frontend bundle is the most honest documentation of the app: it contains every API route the UI calls, parameter names, internal/unauthenticated endpoints, infrastructure hostnames, and sometimes hardcoded keys. Source maps (`.js.map`) are the holy grail — they expose the original unminified source with comments and variable names. For DOM XSS, trace how user input (`location.hash`, query params, postMessage) flows into sinks (`innerHTML`, `document.write`, `eval`) — that flow, not the sink alone, is the bug.

## Scope guard

Load `scope-guard` first; only explicitly in-scope hosts. Fetching live JS is active recon — respect rate limits. Never write raw secret values to outputs or notes (type + location only, value redacted).

## Run

1. Inputs: `live-hosts.txt`, `archived-js.txt` from `historical-recon`.
2. Collect live JS (subjs / `katana -js-crawl -jc`) + archived → dedupe → `js-files.txt`; prioritize `.map` files.
3. Download bodies to a scratch dir outside the repo (modest threads).
4. Extract endpoints + params with xnLinkFinder/LinkFinder → `js-endpoints.txt`, `js-params.txt`; grep `fetch(`/`axios` and `/api/`-style paths.
5. Secrets → delegate to `js-secret-hunt` (redacted output only).
6. Grep DOM sinks and trace their sources → candidates for `xss/dom-xss`.
7. Emit ready-to-run curl commands for the top endpoints; rank **Leads** (lead schema: DESIGN.md) in the report + JSON.

## Outputs

Under `outputs/recon/<D>/`: `js-files.txt`, `js-endpoints.txt`, `js-params.txt`, `js-secrets.txt` (redacted), `js-analysis.md` (curl block + Leads), `js-analysis.json`; append to `notes/`.

**Feeds**: `02-enumeration/param-mining`, `02-enumeration/api-enumeration`, `disclosure/info-leak`, `xss/dom-xss`. Tool install/usage: `reference.md`; concrete runs: `examples.md`.
