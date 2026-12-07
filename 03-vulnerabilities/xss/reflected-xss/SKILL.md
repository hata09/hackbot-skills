---
name: reflected-xss
description: Find reflected XSS on in-scope endpoints — determine the reflection context (HTML body / attribute / JS string / URL), pick context-aware payloads, bypass filters and CSP, confirm execution in a real browser. Use when the task mentions "reflected XSS", "XSS", "HTML injection", "CSP bypass", "gf xss", "payload polyglot".
---

# reflected-xss

Scanners find reflections; only context analysis finds exploitable XSS. The same `"><svg onload=...>` fails in five different ways depending on where it lands — HTML body, attribute, JS string, URL — and each context needs its own encoding escape. The loop is: identify input points (params from `param-mining`, archived URLs with `gf xss`-style patterns), reflect a marker, determine the context from the response HTML, test a baseline payload, observe the filter (blacklist / encoding / WAF / CSP), select the matching bypass, and confirm execution in a real browser (screenshot = PoC). CSP is not a stop sign: look for whitelisted domains with JSONP/script gadgets, `unsafe-inline` gaps, or policy injection points.

## Scope guard

Load `scope.json` via `scope-guard`; in-scope hosts only, within rate limits. Proof with `alert(document.domain)`-class payloads on your own session — never fire payloads at other users. Self-XSS is usually not rewarded (check `checklist.json`).

## Run

1. Inputs: `outputs/enumeration/<D>/params-all.txt`, `fuzz-targets.txt`, archived parameterized URLs.
2. Reflect a unique marker (`xss'"><zz`) per param via qsreplace/ffuf; grep responses for the marker → reflection points list.
3. For each reflection, determine context: inside tag? attribute value? JS string? `href`? comment? Use `curl` + view-source; note quoting and encoding applied.
4. Baseline payload per context; then bypass the observed filter: blacklist → case/encoding/comment tricks (`<svg/onload=...>`, `"` escapes per context); WAF → double-encoding, param pollution; CSP → gadget hunt (JSONP on whitelisted domains, unsafe-inline script tags, base-uri).
5. Confirm in a real browser (headless chromium screenshot of `alert(1)` or a collaborator callback for blind contexts); blind XSS (admin panels, emails) via XSS Hunter/KnoxSS/self-hosted webhook.
6. Rank **Leads** (endpoint, param, context, bypass, CSP status, execution proof) in report + JSON.

## Outputs

Under `outputs/vulns/<D>/`: `xss-reflections.txt`, `xss-leads.json` (`[{ "endpoint", "param", "context", "filter", "bypass", "csp", "proof", "severity_hint" }]`), `reflected-xss.md` (with Leads); append to `notes/`.

**Feeds**: confirmed leads → `04-reporting/triage-findings`. Details: `reference.md`; examples: `examples.md`.
