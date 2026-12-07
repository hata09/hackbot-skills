---
name: ssrf-hunt
description: Find and prove SSRF on in-scope endpoints that fetch user-supplied URLs — OOB confirmation first, then internal-network and cloud-metadata targeting (AWS/GCP/Azure IMDS), with filter bypasses (IP encodings, redirects, DNS rebinding, parser confusion). Use when the task mentions "SSRF", "server-side request forgery", "internal network", "cloud metadata", "169.254.169.254", "webhook URL".
---

# ssrf-hunt

SSRF is the app making requests for you. The hunt starts from every parameter that takes a URL (webhooks, avatars, imports, previews, "fetch-url" APIs — mined from params and JS endpoints), confirms server-side execution out-of-band (collaborator/webhook callback), then maps the internal surface: localhost services, RFC1918 ranges, and cloud metadata (169.254.169.254 AWS — IMDSv2 needs a PUT token first; GCP needs `Metadata-Flavor` header; Azure IMDS). Blocklists are reliably bypassable: IP encodings (decimal/hex/octal), alternative localhost forms, 302 redirect chains, DNS rebinding (rbndr/1u.ms), and parser-confusion tricks (`@`, backslash variants). Proof stays read-only: metadata credentials, internal service banners — no pivoting beyond proof.

## Scope guard

Load `scope.json` via `scope-guard`; in-scope hosts only. Internal/metadata targets are reached *through the in-scope app's fetch*, never scanned directly (that's `port-surface`'s job, with its own rules). Read-only proof; no data exfiltration beyond the minimum (redact in evidence).

## Run

1. Inputs: `outputs/enumeration/<D>/params-all.txt`, `api-endpoints.txt`, `js-endpoints.txt` — grep for `url, uri, link, href, webhook, callback, fetch, proxy, import, avatar, image, src, feed, next, redirect` → `ssrf-candidates.txt`.
2. OOB confirm per candidate: point the param at your collaborator/interactsh/webhook.site URL; a callback = SSRF confirmed. Record which params reflect the response (full SSRF) vs blind.
3. Internal surface: `http://127.0.0.1`, `http://localhost`, `http://[::1]`, common admin ports (80/8080/9200/6379/8500) — look for banners/errors in reflected responses or timing.
4. Cloud metadata: AWS `http://169.254.169.254/latest/meta-data/` (IMDSv2: PUT `/latest/api/token` first if the fetch allows methods/headers), GCP `http://metadata.google.internal/computeMetadata/v1/` + `Metadata-Flavor: Google`, Azure `http://169.254.169.254/metadata/instance?api-version=2021-02-01`.
5. Filter bypasses: decimal (`2130706433`) / hex (`0x7f000001`) / octal (`0177.0.0.1`) IPs, short forms (`127.1`), `0.0.0.0`, DNS names resolving to internal (rebinding via rbndr.us/1u.ms if TTL games needed), redirect chain (your server 302 → internal), scheme tricks (`gopher://`, `file://` where supported), parser confusion (`http://expected@127.0.0.1/`).
6. Rank **Leads** (endpoint, param, internal target reached, proof, severity_hint — metadata creds = critical) in report + JSON.

## Outputs

Under `outputs/vulns/<D>/`: `ssrf-candidates.txt`, `ssrf-leads.json` (`[{ "endpoint", "param", "oob": bool, "target": "internal|metadata", "bypass", "proof", "severity_hint" }]`), `ssrf-hunt.md` (with Leads); append to `notes/`.

**Feeds**: confirmed leads → `04-reporting/triage-findings`. Details: `reference.md`; examples: `examples.md`.
