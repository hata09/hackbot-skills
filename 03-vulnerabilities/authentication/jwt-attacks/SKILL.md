---
name: jwt-attacks
description: Sub-skill of broken-auth — JWT-specific attacks on in-scope apps: alg=none, RS256→HS256 key confusion, weak-secret offline cracking (own tokens only, policy permitting), claim tampering (user_id/role), missing exp/nbf. Invoke when broken-auth's flow mapping finds JWT-based auth.
---

# jwt-attacks (sub-skill of `broken-auth`)

**What**: JWTs fail in predictable ways: `alg: none` accepted, asymmetric→symmetric confusion (sign HS256 with the public RSA key), weak HMAC secrets crackable offline, and claims trusted without re-validation. Output: `outputs/vulns/<D>/jwt-leads.json`.

## Scope guard

In-scope hosts only. Crack/analyze only tokens you legitimately hold (your own sessions) and only if the policy allows active auth attacks. Never forge tokens for other users; proof = your own token's claims changed server behavior.

## Run

1. Collect JWTs: login response, Authorization headers, cookies — from your own sessions.
2. Decode header+payload (jwt.io, `jwt_tool`, or base64): note alg, claims (sub, role, scope, exp, iss, aud).
3. alg=none: strip signature, set alg=none, resend — accepted? lead.
4. RS256→HS256: if alg is RS256, re-sign with the public key as HMAC secret (jwt_tool `RS256→HS256`); public key often at `/.well-known/jwks.json`.
5. Weak secret: `hashcat -m 16500 token.txt rockyou.txt` (own token only) — cracked secret = forge anything.
6. Claim tampering: change `role`/`user_id`/`scope` in payload, re-sign only with a key you hold; test if server trusts claims (privilege escalation → handoff to `broken-authz`).
7. Missing exp/nbf, none-validated, key-id injection (`kid` path traversal to a known file) — cheap checks.
8. Log leads; hand to `broken-auth`.

Tools: jwt_tool (pip), hashcat 16500, jwks endpoints; details: `broken-auth/reference.md`.
