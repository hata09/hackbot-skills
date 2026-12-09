# chain-discovery — Reference: corpora, queries, foothold table

Load on demand.

## Foothold → primitive → consumers

| Finding gives… | Primitive | Known consumers (search these) |
|---|---|---|
| SQLi (auth) | arbitrary query / auth bypass | cred dump → admin panel → RCE chains; SQLi→`INTO OUTFILE` (policy-gated); SQLi→UDF |
| SQLi (search/read) | data read | read tokens/keys in DB → forge JWT → admin |
| XSS (reflected/DOM/stored) | JS in victim context | session theft, auto-CSRF admin actions, keylog, crypto-mining (forbidden), CSP bypass gadgets |
| IDOR/BOLA | object R/W cross-user | enumerate → admin objects → authz escalation; mass assignment |
| SSRF | internal reach | IMDS creds, internal admin panels, gopher Redis, metadata→pivot |
| Info leak (source/.git/backup) | code + secrets + hostnames | creds in repo → login; internal hosts → SSRF chain; version → known CVE chain |
| Open redirect | redirect control | OAuth code theft (redirect_uri), phishing, token leak via referer |
| LFI/traversal | file read | /proc/self/environ + UA injection (policy-gated RCE), php://filter → source, log poisoning |
| Upload bypass | file write | webshell (policy-gated), stored XSS via SVG/HTML upload, polyglot |
| JWT flaws | forged identity | role claim → admin API; kid injection; algorithm confusion |
| 2FA/captcha leak | auth bypass | direct login as victim; backup codes reuse |
| Cache poisoning | stored response control | stored XSS to all users, session fixation |
| Deserialization | object injection | gadget chains per language (ysoserial/ysoserial.net, PHPGGC) |

## Corpora & search strategy

Search with the primitive + stack + "chain"/"escalate"/"bypass":

- **HackTricks** (book.hacktricks.xyz) — per-tech "pentesting" + escalation pages.
- **PayloadsAllTheThings** (github swisskyrepo) — per-vuln payload + bypass notes.
- **HackerOne disclosed reports** — search `hackerone.com/hacktivity?query=<primitive>` + `h1 <tech> chain` writeups; great for real-world chains (e.g. "SSRF to RCE via gopher Redis").
- **PortSwigger Daily Swig / research** — logic chains (e.g. OAuth + redirect_uri).
- **CVE/NVD + GitHub advisories** — version from tech-fingerprint → known exploit chains for that version.
- **GTFOBins** — post-file-read / post-SSRF exec primitives (policy-gated).
- **CTF writeups** (ctftime, github writeup repos) — chaining methodology even if target differs.
- **Bug bounty writeup blogs** (infosecwriteups, nahamsec, etc.) — `"chain" <vuln> to <impact>`.

Log every query + URL in `notes/`. Anti-FOMO: 3 solid sources per primitive is enough; stop when chains repeat.

## Known real-world chain patterns (from H1 Hacktivity + top writeups)

- **Reset poisoning**: Host-controlled reset link → token theft → ATO (multiple paid reports; check `config/host-header` first).
- **Takeover chains**: dangling CNAME/S3 bucket → serve JS → cookie theft on a trusted subdomain.
- **Cache-to-XSS**: unkeyed header/param → poisoned JS served to all visitors.
- **Metadata-to-RCE**: SSRF → IMDSv2 token → role creds → internal services.
- **OAuth code theft**: open redirect or lax redirect_uri → auth code → token exchange (no PKCE).
- **Secret-in-repo chains**: exposed `.git`/source map → hardcoded creds/API keys → internal or admin access.

## Feasibility check per link

For each candidate chain link: (1) endpoint exists on target (app-map), (2) version/stack matches the writeup, (3) in scope, (4) technique allowed by policy, (5) auth context reachable with own accounts. One failing link → whole chain `rejected` with reason.
