---
name: 403-bypass
description: Bypass 401/403 access controls on in-scope hosts — path tricks (case, encoding, `//`, `/./`, trailing slash/dot, null byte), method tampering, and proxy-trust headers (X-Forwarded-For, X-Original-URL, etc.). Use when the task mentions "403 bypass", "401 bypass", "access control bypass", "WAF bypass on paths", "X-Forwarded-For".
---

# 403-bypass

A 403 usually means the route exists and a rule said no — so attack the rule's assumptions: exact-path matching (case, URL-encoding, dot-segments, double slashes, trailing slash/dot, null byte), verb-based rules (GET vs POST/PUT), and proxy-trust headers the app believes (X-Forwarded-For, X-Real-IP, X-Original-URL, X-Rewrite-URL, True-Client-IP...). A 200 (or 302 to the resource) after a variant is the bypass. Test systematically per protected path, record the baseline, and confirm by hand with curl. Header-spoofing bypasses only count where the app demonstrably trusts the header for access decisions.

## Scope guard

Load `scope.json` via `scope-guard`; in-scope hosts only, rate limits + custom headers apply. Header-spoofing is only tested to prove access-control decisions, not to hide origin for abuse. Log every variant's status.

## Run

1. Inputs: protected paths from `app-map.json` / `discovered-paths.txt` / `api-endpoints.txt` that return 401/403 for your role.
2. Baseline: record status for each protected path as anon and as your low-priv user.
3. Path variants per path: `/AdMiN`, `/%61dmin`, `//admin`, `/admin/./`, `/admin/../admin`, `/admin/`, `/admin.`, `/admin%00`, `;/admin`, `%2e%2e`. Automate with ffuf wordlist of variants at low rate.
4. Method tampering: GET/HEAD/OPTIONS/POST/PUT on the same path — some rules only guard GET.
5. Proxy-trust headers: `X-Forwarded-For: 127.0.0.1`, `X-Real-IP`, `X-Client-IP`, `X-Originating-IP`, `X-Remote-IP`, `X-Custom-IP-Authorization`, `True-Client-IP`, `Forwarded: for=127.0.0.1`, `X-Original-URL: /admin`, `X-Rewrite-URL: /admin`.
6. Confirm each bypass manually with curl; check the response actually contains the protected resource (not just a different error).
7. Rank **Leads** (path, variant/header, baseline vs bypassed status, proof) in report + JSON.

## Outputs

Under `outputs/vulns/<D>/`: `403-candidates.txt`, `403-bypass-leads.json` (`[{ "path", "variant", "type": "path|method|header", "baseline", "bypassed", "proof", "severity_hint" }]`), `403-bypass.md` (with Leads); append to `notes/`.

**Feeds**: confirmed leads → `04-reporting/triage-findings`. Details: `reference.md`; examples: `examples.md`.
