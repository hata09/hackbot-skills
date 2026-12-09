# RESOURCES — xss (reflected-xss, dom-xss)

- OWASP A05:2025 (XSS folded in) + WSTG INPV (reflected) / CLNT (DOM) + PortSwigger XSS labs.
- Context-aware payloads: reflection context (body/attribute/JS string/URL/comment) decides the escape.
- Tools: gf (`gf xss`), qsreplace + httpx `-mr` (marker reflection), XSS polyglots (PayloadsAllTheThings), Collaborator/XSS Hunter/interactsh (blind), Google CSP Evaluator (JSONP gadgets on whitelisted domains, unsafe-inline).
- DOM XSS: source→sink tracing (location.hash/search, postMessage, referrer, cookie, window.name → innerHTML/eval/document.write/location); DOM Invader (Burp); js-beautify + rg manually.
- Writeups: paid reflected/DOM XSS + CSP-bypass (script gadget) reports on Hacktivity.
- Modern payload-level references (2024+): thehacker.recipes (web section) and HackTricks (book.hacktricks.xyz) for concrete per-tech payloads/bypasses; riramar's Web-Attack-Cheat-Sheet for quick vectors. Use them from reference.md, not as a reading list.
