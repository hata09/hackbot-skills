---
name: host-header
description: Test Host header injection on in-scope apps — the app trusting Host/X-Forwarded-Host to build absolute URLs → password-reset poisoning, cache poisoning, open-redirect chains, routing bypass. Use when the task mentions "Host header", "password reset poisoning", "X-Forwarded-Host", "absolute URL injection".
---

# host-header

Many apps build absolute URLs (reset links, emails, redirects, cache keys) from the `Host` header — if it's not validated against an allowlist, an attacker controls those URLs: password-reset poisoning (victim gets a reset link pointing to evil.com → token theft → ATO), cache poisoning (unkeyed Host in cache key — handoff to `cache-attacks`), open redirect via redirect endpoints using Host, and virtual-host routing bypass. Methodology: baseline requests, then send `Host: evil.com`, `X-Forwarded-Host: evil.com`, duplicated Host headers, absolute-URI request lines, and off-port hosts; watch responses (Location headers, links in bodies/emails via your own reset flow) and cache behavior (HIT with your marker).

## Scope guard

Load `scope.json` via `scope-guard`; in-scope hosts only, rate limits apply. Password-reset poisoning test uses only your own account's reset email. Cache tests: marker-only, handoff to `cache-attacks` for full poisoning.

## Run

1. Baseline: normal request; note where absolute URLs are generated (Location, links in body, reset email link).
2. Inject: `Host: evil.com`, `Host: app.target.com:8080`, `X-Forwarded-Host: evil.com`, two Host headers, `Host: app.target.com.evil.com` — check response Location/body for evil.com.
3. Reset poisoning: request password reset with `Host: evil.com` on your own account; inspect the emailed link (points to evil.com? → lead).
4. Cache: request a cacheable path with `Host: marker-<rand>.evil.com`; re-request with the same Host unauthenticated → HIT with your host = Host unkeyed in cache key → handoff `cache-attacks`.
5. Routing: `Host: internal.target.com` style names if vhosts suspected (from recon).
6. Rank **Leads** (vector, where Host is used, impact, proof, severity_hint) in report + JSON.

## Outputs

Under `outputs/vulns/<D>/`: `hostheader-leads.json` (`[{ "vector", "used_in", "impact", "proof", "severity_hint" }]`), `host-header.md` (with Leads); append to `notes/`.

**Feeds**: confirmed leads → `04-reporting/triage-findings`. Details: `reference.md`; examples: `examples.md`.
