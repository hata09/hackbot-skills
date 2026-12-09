# RESOURCES — authentication (broken-auth, jwt-attacks)

- OWASP Top 10 A07 + WSTG 04-Authentication-Testing (v4.1) — the per-flow test matrix.
- Paid writeups (HackerOne Hacktivity / HexBrain auth class): password-reset token brute force, OTP bypass via blank/reused code, 2FA response tampering, Uber passwordless-signup ATO, session-cookie leaks.
- JWT (sub-skill `jwt-attacks`): OWASP JWT cheat sheet + PortSwigger JWT labs — alg=none, RS256→HS256, kid injection, jku/x5u, weak secret. Tools: jwt_tool, hashcat mode 16500 (own tokens only), ffuf for small-space OTP at low rate.
- Captcha bypass (skill `captcha-bypass`): flaw classes — client-side-only validation, reusable/unbound/predictable tokens, no expiry, missing server-side check on the action's API endpoint. No third-party solving services unless the policy explicitly allows.
- Modern payload-level references (2024+): thehacker.recipes (web section) and HackTricks (book.hacktricks.xyz) for concrete per-tech payloads/bypasses; riramar's Web-Attack-Cheat-Sheet for quick vectors. Use them from reference.md, not as a reading list.
