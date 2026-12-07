---
name: misconfig-hunt
description: Hunt security misconfigurations on in-scope hosts — security headers (CSP/HSTS/etc.), CORS misconfig (wildcard + credentials, origin reflection), cookie flags, web cache poisoning/deception, public cloud buckets, exposed admin panels, debug mode, directory listing. Use when the task mentions "misconfiguration", "CORS", "security headers", "cache poisoning", "cache deception", "S3 bucket", "debug mode".
---

# misconfig-hunt

Misconfigurations are the unglamorous low-hanging fruit: default configs getting worse, exposed buckets, permissive CORS, missing headers. The pass is systematic per live host: (1) security headers baseline (CSP, HSTS, X-Frame-Options, X-Content-Type-Options, Referrer-Policy, Permissions-Policy) from `tech-fingerprint` data; (2) CORS — test `Origin: https://evil.com`, null origin, reflected origins, wildcard-with-credentials; (3) cookies — Secure/HttpOnly/SameSite flags; (4) cache — web cache deception (profile pages + cacheable 404) and poisoning (unkeyed inputs like X-Forwarded-*, fat GET, parameter cloaking per PortSwigger research); (5) cloud storage naming patterns (company-backups/staging/uploads → S3/GCS/Azure, via cloud_enum); (6) exposed admin panels (K8s dashboard, Jenkins, Grafana, phpMyAdmin, Elasticsearch) from `port-surface` + default creds; (7) debug modes, directory listing, TRACE method, verbose errors.

## Scope guard

Load `scope.json` via `scope-guard`; in-scope hosts only, within rate limits. Cache tests: few requests, non-destructive payloads (marker strings), never poison a page other users will see with real impact. Default-cred testing only on panels clearly in scope and only with published default creds, read-only.

## Run

1. Inputs: `outputs/recon/<D>/tech-fingerprint.json`, `live-hosts.txt`, `outputs/enumeration/<D>/open-ports.txt`, `discovered-paths.txt`.
2. Headers/cookies baseline: diff against the checklist; flag missing CSP/HSTS on auth hosts, `Access-Control-Allow-Origin: *` + `Allow-Credentials: true`, reflected origins, missing cookie flags.
3. CORS probes per API endpoint: evil origin, `null`, subdomain of target; check `Access-Control-Allow-Credentials` and whether response data is readable cross-origin (PoC: fetch from evil page context).
4. Cache: deception (`/profile/me.css` style + `x-cache` headers), poisoning (unkeyed header/param on cacheable response; verify with a second request from a clean session; use marker payload, then let it expire / purge if possible) — deep methodology in sub-skill `cache-attacks`.
5. Cloud buckets: wordlist of bucket names × s3.amazonaws.com / storage.googleapis.com / blob.core.windows.net; check ListObjects permission (`?list-type=2`); via cloud_enum.
6. Admin panels from port-surface/discovery: default creds (read-only login test), unauth dashboards.
7. Misc: `TRACE`/`OPTIONS` methods, directory listing on discovered dirs, `.git`/`server-status` (handoff from content-discovery), debug endpoints (`?debug=1`, actuator).
8. Rank **Leads** in report + JSON with severity hints (bucket with PII = high, CORS+creds = high).

## Outputs

Under `outputs/vulns/<D>/`: `misconfig-leads.json` (`[{ "host", "class": "headers|cors|cookies|cache|bucket|admin|debug", "detail", "proof", "severity_hint" }]`), `misconfig-hunt.md` (with Leads); append to `notes/`.

**Feeds**: confirmed leads → `04-reporting/triage-findings`. Details: `reference.md`; examples: `examples.md`.
