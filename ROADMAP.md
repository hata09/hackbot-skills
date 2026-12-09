# Skill Roadmap

Predefined list of skills, by phase. Each entry becomes a skill folder. Status: ☐ todo, ◐ drafting, ● done.

## 00-program-rules
- ● `scope-guard` — load program policy, extract scope (domains, wildcards, exclusions, rate limits), enforce it on every action.
- ● `policy-summarize` — digest a bug bounty policy into an operational checklist (in-scope targets, forbidden techniques, bounty table).
- ● `session-resume` — cross-session/agent resume: reload scope, scan outputs/ + notes/, emit a session brief; sub-agent handoffs via file-path contracts (tasks/pending|done).

Phase doc: `00-program-rules/RESOURCES.md`. Output contract: `outputs/program/<slug>/` (`scope.json` + `scope.md`, `policy-checklist.md` + `checklist.json`), consumed by every other phase's scope guard.

## 01-recon
- ● `passive-recon` — passive footprinting from a single domain (OSINT, certificates, search engines), no packets sent.
- ● `subdomain-discovery` — subdomain enumeration (passive sources + active brute force where allowed).
- ● `js-analysis` — JS analysis: endpoints (live/historical/unauthed), params, APIs, secrets, vulnerable functions, tech stack. Output: MD report + curl commands.
- ● `historical-recon` — wayback/web archive mining for forgotten endpoints and parameters.
- ● `tech-fingerprint` — detect tech stack, versions, known components, misconfigurations.
- ● `recon-loop` — iterative recon/enum until fixpoint: mine results for new seeds (permutations, Chaos/OTX/VT/CT-deep, ASN, JS vocabulary), scope-check, re-run new surface only; advanced sources in its reference.md.
- ● `subdomain-bruteforce` — sub-skill of `subdomain-discovery`: active DNS brute force (wordlists, permutations, wildcard filtering, rate limits).
- ● `archive-deep-mine` — sub-skill of `historical-recon`: deep archive mining (waymore bodies, Common Crawl paging, OTX, archive-vs-live diff).
- ● `js-secret-hunt` — sub-skill of `js-analysis`: secret extraction from JS with mandatory redaction.

Phase doc: `01-recon/RESOURCES.md` — curated best-in-field resources (Haddix TBHM, NahamSec, TomNomNom, PortSwigger, per-discipline writeups) with the anti-FOMO rule: learn the methodology from top researchers, don't chase every new tool.

## 02-enumeration
- ● `content-discovery` — directory/file and content discovery against live hosts.
- ● `param-mining` — parameter discovery (JS-derived, archived params).
- ● `api-enumeration` — API surface mapping, OpenAPI spec discovery, endpoint inventory.
- ● `port-surface` — port/service scan summary focused on web-relevant exposure.
- ● `app-mapping` — understand the app: features, role matrix, ASCII workflow graphs, service map, data flows; emits the first ranked leads.
- ● `param-fuzzing` — sub-skill of `param-mining`: active hidden-param discovery (arjun/x8) on chosen endpoints.
- ● `api-spec-hunt` — sub-skill of `api-enumeration`: OpenAPI/Swagger/GraphQL/Postman spec discovery.

Phase doc: `02-enumeration/RESOURCES.md` — curated best-in-field resources for enumeration (anti-FOMO rule applies). Outputs contract: `outputs/enumeration/<D>/`, inputs from `outputs/recon/<D>/`.

## 03-vulnerabilities (by OWASP family)
- ● `access-control/idor-hunt` — IDOR / BOLA hunting from endpoint inventories.
- ● `access-control/broken-authz` — privilege boundary testing (horizontal/vertical).
- ● `access-control/403-bypass` — 401/403 bypass: path variants (case/encoding/dot-segments), method tampering, proxy-trust headers (X-Forwarded-For, X-Original-URL…).
- ● `authentication/broken-auth` — auth flaws: session, tokens, password reset, OTP.
- ● `authentication/jwt-attacks` — sub-skill of `broken-auth`: alg=none, RS256→HS256, weak secret, kid injection, claim tampering.
- ● `authentication/captcha-bypass` — captcha logic flaws: client-side-only validation, reusable/unbound/predictable tokens, missing check on the API endpoint.
- ● `injection/sqli` — SQL injection (error, boolean, time-based).
- ● `injection/command-injection` — OS command and template injection.
- ● `xss/dom-xss` and `xss/reflected-xss` — DOM/reflected XSS (split per charter).
- ● `ssrf/ssrf-hunt` — SSRF and internal network interaction points.
- ● `file-upload/upload-bypass` — upload filter bypass and exploitation paths.
- ● `business-logic/logic-flaws` — API business logic abuse, race conditions, price/quantity tampering.
- ● `business-logic/race-conditions` — sub-skill of `logic-flaws`: TOCTOU/double-spend via single-packet attack.
- ● `config/misconfig-hunt` — security headers, CORS, cookies, cache poisoning/deception.
- ● `config/cache-attacks` — sub-skill of `misconfig-hunt`: web cache deception + poisoning (unkeyed inputs, cloaking, fat GET).
- ● `disclosure/info-leak` — sensitive data exposure, secrets in responses/bundles.
- ● `chaining/chain-hunt` — post-finding reflection: foothold→pivot, attack-path graphs (ASCII), chain leads with end-of-chain severity.
- ● `chaining/chain-discovery` — deep per-finding reflection + search of public writeup/exploit corpora (HackTricks, PayloadsAllTheThings, H1 reports, CVEs) to DISCOVER chains nobody proposed; link-by-link feasibility validation, rejected chains logged with reason.

## 04-reporting
- ● `triage-findings` — validate leads, eliminate false positives, deduplicate.
- ● `report-write` — produce a submission-ready report (impact, PoC, CVSS, reproduction steps).
- ● `evidence-capture` — sub-skill of `report-write`: per-finding folder with numbered request/response MD files + screenshots + ASCII flow graph (`flow.md`).

Phase doc: `04-reporting/RESOURCES.md`. Output contract: `outputs/report/<program-slug>/<finding-id>/{report.md, flow.md, evidence/}` + `triage.md`/`triaged-findings.json`.

## Planned (gap analysis vs PortSwigger all-topics — see 03-vulnerabilities/GAPS.md)

- ● `xss/stored-xss` — persistence points (profiles, comments, uploads, import/export)
- ● `access-control/csrf` — token flaws, SameSite, method override
- ● `injection/path-traversal` — encodings, filters, php://filter wrappers
- ● `injection/nosqli` — Mongo operators ($ne/$gt/$regex/$where), JSON bodies + param style, auth bypass, blind extraction
- ● `injection/xxe` — external/parameter entities, in-band file read, blind OOB via external DTD, SSRF variant, SVG/SAML/SOAP sinks
- ● `authentication/oauth` — redirect_uri validation, state, code reuse, PKCE, implicit flow, account linking
- ● `config/request-smuggling` — CL.TE/TE.CL/TE.TE/H2.CL/0.CL, time-delay detection, queue poisoning + cache handoff
- ● `xss/prototype-pollution` — __proto__/constructor vectors, canary check, gadget hunt in app JS
- ● `xss/websocket-xss` — CSWSH (Origin check), WS message injection → DOM sinks
- ● `injection/deserialization` — PHP unserialize/phar, Python pickle, Java ysoserial; magic-byte fingerprint; OOB-only proof by default
- ● `api/graphql-attacks` — introspection/suggestions, batch+alias rate-limit bypass, depth DoS, per-field authz, resolver injection
- ● `config/host-header` — Host/X-Forwarded-Host injection: reset poisoning, cache key, redirects, vhost routing

## Notes
- Splitting is expected: any family growing beyond one bug class must be cut down.
- Each vulnerability skill consumes enumeration outputs (endpoint inventories, param lists) and produces `notes/` entries + leads.
