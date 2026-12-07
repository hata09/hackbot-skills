---
name: broken-auth
description: Test authentication flaws on in-scope apps — password reset / OTP / 2FA bypass, session fixation and token weaknesses (JWT alg confusion, weak secrets), login rate-limit and lockout bypass, credential stuffing surface. Use when the task mentions "broken authentication", "password reset", "OTP bypass", "2FA bypass", "session", "JWT", "login brute force".
---

# broken-auth

Authentication bugs are account takeover by another name: password-reset tokens that can be brute-forced or predicted, OTP/2FA that accepts blank/reused codes, sessions that don't expire or are fixed at login, and JWTs signed with weak secrets or accepting `alg: none`. The methodology is per-flow: map every auth flow (login, register, reset, OTP, SSO, session refresh), then attack each token and each rate limit — with your own accounts only, and within the program's brute-force rules (many programs cap login attempts; respect them or use the policy-sanctioned path).

## Scope guard

Load `scope.json` via `scope-guard`; in-scope hosts only. Only your own test accounts — never target real users' credentials. Respect rate limits and any policy rule on brute forcing/credential stuffing. Token cracking (hashcat/john on JWT secrets) only on tokens you legitimately hold and only if the policy allows.

## Run

1. Map auth flows from enumeration outputs: login, register, password reset (request + confirm endpoints), OTP/2FA verify, SSO callback, session refresh, logout. Inputs: `api-endpoints.txt`, `discovered-paths.txt`, archived auth URLs.
2. Password reset: request reset for your account; analyze token (length, entropy, expiry, single-use?); probe the confirm endpoint for rate limiting — if absent and token space small (timestamp-based), that is a lead. Try token reuse, token for other accounts (swap email/uid param), predictable tokens.
3. OTP/2FA: blank code, `000000`, reused code, code from another session, response manipulation (change `success:false`→`true` client-side then replay), missing rate limit on verify endpoint (small space: 4-6 digits).
4. Sessions: cookie flags (Secure/HttpOnly/SameSite), session id rotation at login (fixation), expiry/absolute timeout, logout invalidation server-side, concurrent sessions.
5. JWT: decode (jwt.io/jwt_tool), check alg (none/RS256→HS256 confusion with public key as HMAC secret), weak secret (hashcat/john wordlist attack on your own token), missing exp, claims tampering (user_id/role).
6. Login: lockout policy, rate limit per IP vs per account (rotate via X-Forwarded-For only if policy allows), credential-stuffing surface (no generic error messages is the fix — verbose errors are a lead), default/weak creds on admin panels found in recon.
7. Rank **Leads** with account-takeover impact hints in report + JSON.

## Outputs

Under `outputs/vulns/<D>/`: `auth-flows.txt`, `auth-leads.json` (`[{ "flow", "endpoint", "issue", "evidence", "severity_hint" }]`), `broken-auth.md` (with Leads); append to `notes/`.

**Feeds**: confirmed leads → `04-reporting/triage-findings`. Details: `reference.md`; examples: `examples.md`.
