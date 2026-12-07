# RESOURCES — Best-in-field reading for vulnerability hunting (03)

Anti-FOMO rule: bug-class methodology is durable; learn it from OWASP + top writeups,
then apply with the tools that fit the program's scope and rate limits.

## access-control (idor-hunt, broken-authz)

- OWASP Top 10 A01 Broken Access Control (2025 edition, top10.owasp.org) — IDOR, forceful browsing, verb tampering, privilege escalation; real-world example (McHire IDOR + default credentials).
- OWASP WSTG AUTHZ tests (AUTHZ-01..05) and AUTHN tests — the checklist behind both skills.
- OWASP Authorization Cheat Sheet — least privilege, deny by default, horizontal + vertical.
- Burp extensions: **Autorize** (multi-account access-control automation), **GAP** (proxy-history analysis), Turbo Intruder (throttled ID fuzzing).
- Writeups: HackerOne Hacktivity IDOR/BOLA reports — read the "impact" sections to calibrate severity.

## Other families (filled as each family is built)

- authentication, injection, xss, ssrf, file-upload, business-logic, config, disclosure — sections appended per family with their OWASP references and top writeups.
