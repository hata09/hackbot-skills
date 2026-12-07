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
- JWT (sub-skill `jwt-attacks`): OWASP JWT cheat sheet + PortSwigger JWT labs — alg=none, RS256→HS256, kid injection, jku/x5u, weak secret. Tools: jwt_tool, hashcat mode 16500 (own tokens only), ffuf for small-space OTP probing at low rate.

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

## ssrf (ssrf-hunt)

- OWASP A10 SSRF + WSTG INPV-19; PayloadsAllTheThings "Server Side Request Forgery" — bypass wordlists (decimal/hex/octal IPs, nip.io, redirect chains, gopher/file schemes).
- Orange Tsai's URL-parser-confusion research — filter vs HTTP-client parser mismatches (`@`, backslashes).
- Cloud metadata: AWS IMDS (v1 vs v2 PUT-token flow), GCP `Metadata-Flavor` header, Azure IMDS — Bug Bounty Playbook SSRF escalation path to criticals.
- Tools: Burp Collaborator / interactsh / webhook.site for OOB, rbndr.us / 1u.ms for DNS rebinding, ffuf for param fuzzing.

## file-upload (upload-bypass)

- OWASP WSTG "Test Upload of Malicious Files" + Unrestricted File Upload cheat sheet; CWE-434.
- Validation layers to attack in order: client-side JS → extension blacklist/whitelist → Content-Type → magic bytes → content inspection → size → filename sanitization.
- Payload classes: polyglots (GIF89a/PNG header + code), SVG/HTML stored XSS, .htaccess/web.config, path-traversal writes, parser-CVE files (ImageMagick/FFmpeg/ExifTool), PayloadsAllTheThings upload wordlists.
- Writeups: "Hunting RCE via File Uploads" (DEV Community 2026) — payout ranges for upload-RCE vs SVG-XSS.

## business-logic (logic-flaws)

- OWASP A04 Insecure Design + WSTG 10-Business-Logic-Testing; "Business Logic Flaws: A Bug Hunter's Handbook" (InfoSec Write-ups) — tamper checklist (negative/fractional/zero/type-confusion, HPP, mass assignment, boolean flips).
- Race conditions (sub-skill `race-conditions`): PortSwigger "Smashing the state machine" (single-packet attack, 4-10x timing improvement), Burp Turbo Intruder `race-single-packet-attack`; TOCTOU on redeem/transfer/vote/checkout/one-time tokens.
- HackerOne data: logic bugs = ~45% of payout dollars in crypto programs — highest ROI class that scanners miss.

## config (misconfig-hunt)

- OWASP A02:2025 Security Misconfiguration (rose to #2 in 2025 ranking); WSTG config-management tests.
- CORS: reflected-origin + credentials, null origin, wildcard-with-credentials.
- Cache (sub-skill `cache-attacks`): PortSwigger "Web Cache Entanglement" paper (cache-key bugs, parameter cloaking, fat GET) + Web Cache Deception methodology; GitHub $10k fat-GET writeup; PortSwigger cache labs.
- Cloud buckets: cloud_enum, naming-pattern wordlists; exposed admin panels + default creds via Shodan/Censys.
- Tools: securityheaders.com, nuclei misconfig templates (detect-only).

## disclosure (info-leak)

- OWASP A02:2025 (exposure) + WSTG info-gathering; CWE-200/209/532/538.
- Classes: secrets in JS (SecretFinder/TruffleHog/gitleaks), source maps (`.js.map`), exposed VCS dirs (git-dumper), stack traces, internal data in headers/bodies, public-repo secrets, user enumeration via response diffs.
- Writeups: paid reports for exposed .git / S3 / source maps on Hacktivity — note how impact was argued (what the leak unlocked).

All 03 families are now covered — this file is complete.
