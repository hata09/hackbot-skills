# RESOURCES — Best-in-field reading for enumeration

Curated resources for content discovery, param mining, API enumeration and port surface.
Same anti-FOMO rule as `01-recon/RESOURCES.md`: learn the *methodology* from top
practitioners; tools churn, thinking doesn't. Pick tools that fit the program's scope
and rate limits — don't adopt every new release.

## Content discovery

- **SecLists** (github.com/danielmiessler/SecLists) — `Discovery/Web-Content/`: common.txt, raft-*, burp-parameter-names. The standard wordlists.
- ffuf (github.com/ffuf/ffuf) and feroxbuster (github.com/epi052/feroxbuster) docs — FUZZ placement, `-ac` auto-calibration, recursion.
- Jason Haddix TBHM — content discovery section: 403-is-not-a-dead-end, backup-file patterns, `.git` exposure.
- OWASP WSTG — "Testing for Old, Backup and Unreferenced Files".

## Param mining

- **arjun** (github.com/s0md3v/Arjun) — hidden-parameter discovery by response analysis.
- **x8** (github.com/Sh1Yo/x8) — fast response-diff param scanner.
- **ParamSpider** (github.com/devanshbatham/ParamSpider) — params mined from Wayback data.
- **gf** + custom patterns (github.com/tomnomnom/gf) — filtering URL dumps by param/shape.
- qsreplace / anew (tomnomnom) — FUZZ prep and dedupe in pipelines.

## API enumeration

- **Kite Runner** (github.com/Assetnote/kite) — wordlist-driven API route scanning (routes-large.kite).
- httparchive API routes wordlists — real-world observed API paths.
- OpenAPI/Swagger discovery: common spec locations (`swagger.json`, `openapi.json`, `v2/v3/api-docs`, `/docs`, `/redoc`, `.well-known/openapi.json`).
- GraphQL: introspection query basics + common paths (`/graphql`, `/graphiql`, `/playground`) — PortSwigger Web Security Academy GraphQL labs.
- Jason Haddix TBHM — API endpoint discovery: version/prefix variation (`/api/v2`, `/api/internal`), method variation.

## Port surface

- **naabu** (ProjectDiscovery) docs — `-top-ports`, `-rate`, `-verify`; when to go full `-p -`.
- nmap NSE essentials for service detection on found ports only.
- Cloud metadata endpoints (AWS 169.254.169.254, GCP metadata.google.internal + Metadata-Flavor header, Azure IMDS) — reached via SSRF, never scanned.
- Program policies: check port-scanning rules before any naabu/masscan run.

## Cross-cutting

- Jason Haddix — The Bug Hunter's Methodology (recon + application analysis sections).
- PortSwigger Web Security Academy; OWASP WSTG (all enumeration chapters).
- HackerOne Hacktivity / Bugcrowd writeups — read the "how I found it" sections.
