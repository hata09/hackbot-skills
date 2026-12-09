---
name: oauth
description: Test OAuth 2.0 / OIDC flows of in-scope apps — redirect_uri validation (open redirect → code theft), missing/weak state (CSRF on the flow), code reuse, PKCE absence, implicit-flow tokens in fragments, account-linking pre-account takeover. Use when the task mentions "OAuth", "OIDC", "redirect_uri", "authorization code", "account linking", "login with...".
---

# oauth

OAuth bugs live in the redirects and the codes: a `redirect_uri` validated loosely (prefix/wildcard — RFC 9700 now mandates exact match) lets an attacker steal the authorization code via open redirect and exchange it (no PKCE) for tokens; a missing `state` allows CSRF login (victim logged into attacker's account); reusable codes, implicit-flow tokens in URL fragments (leak via Referer/history), and account-linking flows that trust the provider's email without verification → pre-account takeover. Map the flow first (authorize URL, client_id, redirect_uri, response_type, scope, PKCE), then attack each step with your own two accounts.

## Scope guard

Load `scope.json` via `scope-guard`; in-scope hosts only. Test only with your own accounts on the target's OAuth client; never touch third-party IdP accounts. Rate limits apply.

## Run

1. Find OAuth flows: "Login with X" buttons, `/oauth/authorize`, `/.well-known/openid-configuration`, callback endpoints — from `app-map.json`, JS endpoints, discovered paths.
2. Read the discovery doc: grant types, PKCE support, token endpoint auth.
3. redirect_uri tests: exact, prefix (`https://app.t.com/cb.evil.com`), wildcard, open redirect on the client (`redirect_uri=https://app.t.com/cb?next=//evil.com`), `//evil.com`, encoded variants. Goal: capture a code on your server.
4. state: absent → CSRF login PoC; predictable/missing validation.
5. Code handling: replay the same code twice; use code cross-client; exchange without secret when PKCE absent; implicit flow (`response_type=token`) → token in fragment.
6. Account linking: link flow trusting unverified email → create provider account with victim's email → link → takeover (own test accounts only).
7. Rank **Leads** (flow, flaw, PoC, severity_hint — account takeover = critical) in report + JSON.

## Outputs

Under `outputs/vulns/<D>/`: `oauth-flows.txt`, `oauth-leads.json` (`[{ "flow", "flaw", "poc", "severity_hint" }]`), `oauth.md` (with Leads); append to `notes/`.

**Feeds**: confirmed leads → `04-reporting/triage-findings`. Details: `reference.md`; examples: `examples.md`.
