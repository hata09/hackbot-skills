# RESOURCES — access-control (idor-hunt, broken-authz)

- OWASP Top 10 A01 Broken Access Control (2025, top10.owasp.org) — IDOR, forceful browsing, verb tampering, privilege escalation; real example (McHire IDOR + default creds).
- OWASP WSTG AUTHZ-01..05 + AUTHN tests; OWASP Authorization Cheat Sheet (least privilege, deny by default, horizontal + vertical).
- Burp extensions: **Autorize** (multi-account access-control automation), **GAP** (proxy-history analysis), Turbo Intruder (throttled ID fuzzing).
- Writeups: HackerOne Hacktivity IDOR/BOLA reports — read the impact sections to calibrate severity.
- 403/401 bypass (skill `403-bypass`): path variant lists (case, encoding, `//`, `/./`, trailing slash/dot, null byte), method tampering, proxy-trust header table (X-Forwarded-For, X-Real-IP, X-Original-URL, True-Client-IP, Forwarded).
