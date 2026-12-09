# broken-auth — Reference: per-flow test matrix, tools

Load on demand. Maps to OWASP Top 10 A07 (Identification & Authentication Failures) + WSTG 04-Authentication-Testing.

## Per-flow test matrix

| Flow | Tests |
|---|---|
| Password reset | token entropy/expiry/single-use; confirm-endpoint rate limit; token swapped to victim email/uid; token reuse after use; user enumeration via response diff |
| OTP / 2FA | blank code, 000000, replay used code, cross-session code, response tampering, verify-endpoint rate limit (4-6 digit space) |
| Session | fixation (id before login == after), rotation on login, expiry, server-side logout, cookie flags |
| JWT | alg=none, RS256→HS256 with public key, weak secret (offline crack of own token), missing exp/nbf, claim tampering |
| Login | lockout, per-account vs per-IP rate limit, generic vs verbose errors, default creds on admin panels |
| SSO/OAuth | callback validation, state param, redirect_uri open redirect → token theft, client-side JWT (Zendesk-style) |

## Tools

| Tool | Role | Install/usage |
|---|---|---|
| jwt_tool | JWT decode/analyze/alg-confusion tests | `pip install jwt_tool` or github.com/ticarpi/jwt_tool |
| hashcat / john | Offline JWT-secret cracking (own tokens only, policy permitting) | `hashcat -m 16500 jwt.txt wordlist.txt` |
| ffuf | Rate-limit probing on OTP verify (small space, low rate) | `ffuf -u https://app.t.com/verify -d 'code=FUZZ' -w <(seq -f '%06g' 0 999999) -rate 10 -mc 200` |
| Burp Repeater | response tampering, token reuse | manual |
| curl | confirm every lead manually | see examples |

## Rules

- Own accounts only; never touch real users.
- Respect anti-brute-force policy; when a flow lacks rate limiting, prove it with a *small* sample (e.g. 20 requests), not a flood.
- Record every probe's expected-vs-got in `notes/`.

## Modern bypass classes (2024+)

- **Password-reset poisoning**: reset link built from attacker-controlled `Host` header → token lands on attacker domain (pairs with `config/host-header`).
- **MFA/2FA**: response tampering (`mfaVerified=true`), step skipping in the MFA flow, backup-code reuse/lack of invalidation, TOTP secret disclosure (time-window + replay).
- **Session fixation**: session ID accepted pre-auth and unchanged post-login; cookie flags (Secure/HttpOnly/SameSite) missing.
- **OTP brute force**: only at very low rate within program limits, with lockout detection — log attempts in `notes/`.

## Best-in-field reading

See `../RESOURCES.md` (this family).
