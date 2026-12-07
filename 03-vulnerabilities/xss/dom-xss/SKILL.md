---
name: dom-xss
description: Find DOM-based XSS by tracing sources (location.hash/search, postMessage, document.referrer, cookies, window.name) to sinks (innerHTML, document.write, eval, location.href, jQuery $()/html()) in the app's JavaScript, using the sink list from js-analysis. Use when the task mentions "DOM XSS", "client-side XSS", "source to sink", "location.hash", "DOM Invader", "postMessage".
---

# dom-xss

DOM XSS never touches the server: user-controlled data flows through client-side JS from a *source* into a *sink* with no sanitization. The payload is in the URL fragment or a postMessage, so WAFs never see it. The hunt starts from the DOM-sink list produced by `js-analysis` (innerHTML, eval, document.write, location assignments, jQuery sinks) and traces each backward to a reachable source; then confirm the flow live — inject into `location.hash`, observe execution. Tools like Burp's DOM Invader automate source→sink tracing in a real browser; manual tracing with grep + beautified JS covers the rest.

## Scope guard

Load `scope.json` via `scope-guard`; in-scope hosts only. Proof payloads on your own browser session only (`alert(document.domain)` / collaborator callback); never weaponize against other users.

## Run

1. Input: DOM-sink candidates from `outputs/recon/<D>/js-analysis.json` (dom_sinks) + `js-files.txt`; beautify bundles (js-beautify) for tracing.
2. For each sink: trace arguments backward to a source — `location.hash`, `location.search`, `URLSearchParams`, `document.referrer`, `document.cookie`, `window.name`, `postMessage` data. Unsanitized path = candidate.
3. Verify live: open the page in headless chromium with the payload in the source (`https://app.t.com/#<img src=x onerror=...>`), screenshot execution or catch the collaborator callback.
4. DOM Invader (Burp) or manual: confirm the exact source→sink chain for the report.
5. Also check `javascript:` URLs in href/src assignments and `window.open`/`location` sinks.
6. Rank **Leads** (source, sink, file, payload, proof) in report + JSON.

## Outputs

Under `outputs/vulns/<D>/`: `dom-sinks.txt`, `dom-xss-leads.json` (`[{ "file", "source", "sink", "payload", "proof", "severity_hint" }]`), `dom-xss.md` (with Leads); append to `notes/`.

**Feeds**: confirmed leads → `04-reporting/triage-findings`. Details: `reference.md`; examples: `examples.md`.
