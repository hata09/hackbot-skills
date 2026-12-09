# GAPS — PortSwigger "all-topics" coverage vs our 03-vulnerabilities skills

Reference list: PortSwigger Web Security Academy, ~31 topics (all-topics / all-labs).
Status: ✅ covered · 🟡 partial · ❌ missing (planned below).

| PortSwigger topic | Our skill(s) | Status | Notes |
|---|---|---|---|
| SQL injection (error/UNION/blind boolean/time/OOB/2nd-order) | injection/sqli | ✅ | channels incl. blind+time+OOB in SKILL.md; add 2nd-order to reference |
| Reflected XSS | xss/reflected-xss | ✅ | context table + CSP gadgets |
| DOM XSS | xss/dom-xss | ✅ | source→sink + DOM Invader |
| Stored XSS | — | ❌ | planned: xss/stored-xss (persistence points: profiles, comments, uploads, import/export) |
| XSS contexts | xss/reflected-xss ref | 🟡 | context table present; add SVG/Markdown/file-upload XSS contexts |
| CSRF | — | ❌ | planned: access-control/csrf (token flaws, SameSite, method override, CORS-preflight) |
| Clickjacking | config/misconfig-hunt (XFO check) | 🟡 | headers checked; add UI-redressing test skill or fold into misconfig examples |
| CORS | config/misconfig-hunt | ✅ | reflected/null/wildcard+creds |
| XXE | — | ❌ | planned: injection/xxe (XML parsers, external entities, parameter entities, error/OOB) |
| SSRF | ssrf/ssrf-hunt | ✅ | OOB + metadata + bypasses |
| HTTP request smuggling | — | ❌ | planned: config/request-smuggling (CL.TE/TE.CL, desync, h2) |
| OS command injection | injection/command-injection | ✅ | time/OOB detection, WAF bypass |
| SSTI | injection/command-injection | ✅ | polyglot probes |
| Path traversal / file read | — | ❌ | planned: injection/path-traversal (encodings, filters, wrappers php://filter) |
| Access control (IDOR/BOLA/authz) | access-control/idor-hunt, broken-authz, 403-bypass | ✅ | |
| Authentication (session, reset, OTP) | authentication/broken-auth, jwt-attacks, captcha-bypass | ✅ | |
| Web cache poisoning/deception | config/cache-attacks | ✅ | |
| Business logic flaws | business-logic/logic-flaws | ✅ | tamper + workflow |
| Race conditions | business-logic/race-conditions | ✅ | single-packet |
| Information disclosure | disclosure/info-leak | ✅ | |
| File upload | file-upload/upload-bypass | ✅ | |
| Insecure deserialization | — | ❌ | planned: business-logic/deserialization or injection/deserialization (PHP/Python/Java gadgets, read-only proof) |
| Prototype pollution | — | ❌ | planned: xss/prototype-pollution (client-side, gadget→DOM XSS) |
| NoSQL injection | — | ❌ | planned: injection/nosqli (Mongo $ne/$gt operators, JSON body) |
| GraphQL API vulns | 02 api-spec-hunt (discovery) | 🟡 | discovery ✅; add GraphQL attack skill: introspection abuse, aliases/batching DoS, field suggestions, injection in resolvers |
| API testing | 02 api-enumeration | 🟡 | add mass-assignment/HTTP verb tampering checklist to api-enumeration or new 03 api skill |
| OAuth 2.0 | — | ❌ | planned: authentication/oauth (redirect_uri, state, code reuse, implicit flow, account linking) |
| JWT | authentication/jwt-attacks | ✅ | |
| WebSockets | — | ❌ | planned: xss/websocket-xss (WS message → DOM sink, origin checks, CSWSH) |
| Host header attacks | — | 🟡 | cache poisoning/password-reset poisoning partially in cache-attacks; planned dedicated host-header skill |
| Web LLM attacks | — | ❌ | out of current scope (note only) |

## Planned new skills (same philosophy: 3-pillar authoring, lean SKILL.md + reference + examples, sub-skill only if needed)

Priority order (bug bounty ROI): 1. xss/stored-xss · 2. access-control/csrf · 3. injection/path-traversal · 4. injection/nosqli · 5. injection/xxe · 6. authentication/oauth · 7. config/request-smuggling · 8. xss/prototype-pollution · 9. xss/websocket-xss · 10. injection/deserialization · 11. GraphQL attack skill · 12. host-header attacks.
