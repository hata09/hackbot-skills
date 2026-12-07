# RESOURCES — Best-in-field reading for vulnerability hunting (03)

Anti-FOMO rule: bug-class methodology is durable; learn it from OWASP + top writeups,
then apply with the tools that fit the program's scope and rate limits.

## access-control (idor-hunt, broken-authz)

- OWASP Top 10 A01 Broken Access Control (2025 edition, top10.owasp.org) — IDOR, forceful browsing, verb tampering, privilege escalation; real-world example (McHire IDOR + default credentials).
- OWASP WSTG AUTHZ tests (AUTHZ-01..05) and AUTHN tests — the checklist behind both skills.
- OWASP Authorization Cheat Sheet — least privilege, deny by default, horizontal + vertical.
- Burp extensions: **Autorize** (multi-account access-control automation), **GAP** (proxy-history analysis), Turbo Intruder (throttled ID fuzzing).
- Writeups: HackerOne Hacktivity IDOR/BOLA reports — read the "impact" sections to calibrate severity.

## authentication (broken-auth)

- OWASP Top 10 A07 Identification & Authentication Failures + WSTG 04-Authentication-Testing (v4.1) — the per-flow test matrix.
- Classic paid writeups (HackerOne Hacktivity / HexBrain auth class): password-reset token brute force, OTP bypass via blank/reused code, 2FA response tampering, Uber passwordless signup ATO, session-cookie leaks.
- Tools: jwt_tool (alg confusion, claim tampering), hashcat mode 16500 (JWT HS256 secret), ffuf for small-space OTP probing at low rate.

## injection (sqli, command-injection)

- OWASP Top 10 A05:2025 Injection + WSTG INPV (05-Testing-for-SQL-Injection) — detection → fingerprint → channel selection (in-band/boolean/time/OOB).
- Tools: sqlmap (only after manual confirm; `--technique=B` safer), ghauri, Burp Collaborator/interactsh for OOB, PayloadsAllTheThings wordlists, commix for command injection.
- WAF bypass reference: inline comments, case randomization, double-encoding, newline separators, HPP.
- SSTI: engine-detection polyglots (`${7*7}`, `{{7*7}}`, `<%=7*7%>`) + PayloadsAllTheThings SSTI.
- Writeups: high-payout SQLi reports on Hacktivity (TalkTalk, Heartland-class impact arguments).

## xss (reflected-xss, dom-xss)

- OWASP A05:2025 Injection (XSS folded in) + WSTG INPV (reflected) / CLNT (DOM) + PortSwigger XSS labs.
- Context-aware payloads: reflection context (HTML body / attribute / JS string / URL / comment) decides the escape — scanners reflect, humans exploit.
- Tools: gf (`gf xss`), qsreplace + httpx `-mr` for marker reflection, XSS polyglots (PayloadsAllTheThings), Burp Collaborator / XSS Hunter / interactsh for blind XSS, Google CSP Evaluator for policy bypasses (whitelisted-domain JSONP gadgets, unsafe-inline).
- DOM XSS: source→sink tracing (location.hash/search, postMessage, referrer, cookie, window.name → innerHTML/eval/document.write/location), DOM Invader (Burp) automates it, js-beautify + rg for manual tracing.
- Writeups: paid reflected + DOM XSS reports on Hacktivity; CSP-bypass writeups (script gadgets).

## Other families (filled as each family is built)

- ssrf, file-upload, business-logic, config, disclosure — sections appended per family with their OWASP references and top writeups.
