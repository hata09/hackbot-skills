# GAPS — PortSwigger "all-topics" coverage vs our 03-vulnerabilities skills

Reference list: PortSwigger Web Security Academy, ~31 topics (all-topics / all-labs).
Status: ✅ covered · 🟡 partial · ❌ missing. **All planned gaps are now implemented (52 skills total).**

| PortSwigger topic | Our skill(s) | Status | Notes |
|---|---|---|---|
| SQL injection (error/UNION/blind boolean/time/OOB/2nd-order) | injection/sqli | ✅ | all channels incl. blind+time+OOB+2nd-order |
| Reflected XSS | xss/reflected-xss | ✅ | context table (HTML/attr/JS/URI/SVG/Markdown/upload) + CSP gadgets |
| DOM XSS | xss/dom-xss | ✅ | source→sink + DOM Invader |
| Stored XSS | xss/stored-xss | ✅ | persistence points: profiles, comments, uploads, import/export |
| CSRF | access-control/csrf | ✅ | token flaws, SameSite, method override, CORS-preflight |
| Clickjacking | config/misconfig-hunt | 🟡 | XFO/CSP frame-ancestors checked in headers pass; UI-redress examples in misconfig examples.md |
| CORS | config/misconfig-hunt | ✅ | reflected/null/wildcard+creds |
| XXE | injection/xxe | ✅ | external/parameter entities, error + OOB channels |
| SSRF | ssrf/ssrf-hunt | ✅ | OOB + metadata + filter bypasses |
| HTTP request smuggling | config/request-smuggling | ✅ | CL.TE/TE.CL, desync, h2 |
| OS command injection | injection/command-injection | ✅ | time/OOB detection, WAF bypass |
| SSTI | injection/command-injection | ✅ | polyglot probes |
| Path traversal / file read | injection/path-traversal | ✅ | encodings, filters, wrappers php://filter |
| Access control (IDOR/BOLA/authz) | access-control/idor-hunt, broken-authz, 403-bypass | ✅ | |
| Authentication (session, reset, OTP) | authentication/broken-auth, jwt-attacks, captcha-bypass | ✅ | |
| Web cache poisoning/deception | config/cache-attacks | ✅ | |
| Business logic flaws | business-logic/logic-flaws | ✅ | tamper + workflow |
| Race conditions | business-logic/race-conditions | ✅ | single-packet |
| Information disclosure | disclosure/info-leak | ✅ | |
| File upload | file-upload/upload-bypass | ✅ | |
| Insecure deserialization | injection/deserialization | ✅ | PHP/Python/Java gadgets, read-only proof |
| Prototype pollution | xss/prototype-pollution | ✅ | client-side, gadget→DOM XSS |
| NoSQL injection | injection/nosqli | ✅ | Mongo $ne/$gt operators, JSON body |
| GraphQL API vulns | api/graphql-attacks | ✅ | introspection abuse, aliases/batching, field suggestions, resolver injection |
| API testing | api-enumeration + api/graphql-attacks | ✅ | mass-assignment/verb tampering in api-enumeration checklist |
| OAuth 2.0 | authentication/oauth | ✅ | redirect_uri, state, code reuse, implicit flow, account linking |
| JWT | authentication/jwt-attacks | ✅ | |
| WebSockets | xss/websocket-xss | ✅ | WS message → DOM sink, origin checks, CSWSH |
| Host header attacks | config/host-header | ✅ | cache/reset poisoning, routing bypass |
| Web LLM attacks | — | ❌ | out of current scope (note only) |
| Chaining / footholds | chaining/chain-hunt | ✅ | attack-path graphs, end-of-chain severity |

## Notes

- Every vulnerability family covers its sub-vulnerabilities (e.g. sqli: error/UNION/blind
  boolean/blind time/OOB/2nd-order), not just the headline case.
- Only deliberate exclusion: Web LLM attacks (no LLM targets in scope yet). Add a
  `llm/` family when a program exposes LLM features.
