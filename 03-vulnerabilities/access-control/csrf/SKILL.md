---
name: csrf
description: Test CSRF protections on in-scope state-changing endpoints — missing/absent token, token not validated server-side, token reusable or tied to session cookie, SameSite weaknesses, method override (POST→GET), JSON-CSRF via CORS misconfig. Use when the task mentions "CSRF", "cross-site request forgery", "missing CSRF token", "SameSite", "state-changing GET".
---

# csrf

CSRF is a state change performed in the victim's session without their intent. A missing or unvalidated token on any sensitive action (email change, password change, payment, delete, admin action) is the bug. Test per endpoint: strip the token, blank it, swap in another session's token, replay a used token, switch method (POST→GET with params in URL), send as JSON/text-plain (if no preflight needed) — and check SameSite/Lax gaps (top-level GET navigation). If the app has CORS misconfig (see `misconfig-hunt`), JSON CSRF becomes possible. Always prove with a real PoC page served locally and your own two accounts.

## Scope guard

Load `scope.json` via `scope-guard`; in-scope hosts only. PoC pages are served locally (python http.server) and only ever target your own test account — never a real user. Respect rate limits and custom headers.

## Run

1. Inputs: `app-map.json` flows (sensitive actions list), `api-endpoints.txt` state-changing endpoints (POST/PUT/DELETE/PATCH on email/password/payment/delete/role).
2. For each endpoint: baseline with valid token (200), then: no token, empty token, invalid token, other session's token, replayed token, GET-with-query-params, JSON body with `Content-Type: application/json` and `text/plain`.
3. Check token properties: per-session vs global, predictable (hash of email/timestamp?), regenerated per request?
4. Cookie flags: SameSite=None without Secure? Lax + state-changing GET?
5. CORS preflight: if `Access-Control-Allow-Origin` reflects + credentials (misconfig-hunt lead), JSON CSRF PoC.
6. Build a local HTML PoC (auto-submitting form / fetch) and confirm the state change lands on your test account.
7. Rank **Leads** (endpoint, flaw, PoC, severity_hint) in report + JSON.

## Outputs

Under `outputs/vulns/<D>/`: `csrf-endpoints.txt`, `csrf-leads.json` (`[{ "endpoint", "method", "flaw", "poc", "severity_hint" }]`), `csrf.md` (with Leads + PoC page snippet); append to `notes/`.

**Feeds**: confirmed leads → `04-reporting/triage-findings`. Details: `reference.md`; examples: `examples.md`.
