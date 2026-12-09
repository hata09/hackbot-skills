---
name: captcha-bypass
description: Test CAPTCHA/anti-bot protections on in-scope flows for logic flaws — client-side-only validation, reusable/predictable tokens, missing captcha on the API endpoint, response tampering, short/no expiry. Use when the task mentions "captcha bypass", "bot protection", "rate limit bypass via captcha", "2captcha".
---

# captcha-bypass

CAPTCHAs fail as security controls when the *verification* is weak, not when the image is easy: tokens validated only client-side, tokens reusable after success, predictable/sequential tokens, no expiry, or the protected action's API endpoint simply doesn't check the token at all (the UI does). The methodology is per protected flow (login, register, password reset, OTP, payment): map where the captcha is enforced, replay the action bypassing or reusing the token, and diff responses. Third-party solving services (OCR/2captcha) are only used if the program policy explicitly allows — default is logic-flaw testing with your own requests.

## Scope guard

Load `scope.json` via `scope-guard`; in-scope hosts only. Respect rate limits — the point is proving the captcha isn't enforced server-side with a *small* number of requests, not flooding. Never use paid human-solving services unless the policy allows. Own accounts only.

## Run

1. Identify captcha-protected flows from `app-map.json` / `flows.md` (login, register, reset, OTP, payment, report submission).
2. For each: capture the captcha token issuance (response field, cookie, hidden input). Check: is the token present in the action request? Is validation server-side? Test by (a) omitting the token, (b) sending a garbage token, (c) reusing a token after a successful action, (d) replaying the same token concurrently.
3. API check: call the underlying action endpoint directly (from `api-endpoints.txt`) with valid credentials but no captcha → if it succeeds, captcha is UI-only.
4. Response tampering: intercept the verify response; if success is judged client-side (e.g. JS checks a field), flip it and replay.
5. Token analysis: length/entropy, sequential/predictable values, expiry (wait and replay), binding to session/user.
6. Rank **Leads** (flow, flaw, proof, severity_hint — enables brute force/abuse) in report + JSON.

## Outputs

Under `outputs/vulns/<D>/`: `captcha-flows.txt`, `captcha-leads.json` (`[{ "flow", "endpoint", "flaw", "proof", "severity_hint" }]`), `captcha-bypass.md` (with Leads); append to `notes/`.

**Feeds**: confirmed leads → `04-reporting/triage-findings`. Details: `reference.md`; examples: `examples.md`.
