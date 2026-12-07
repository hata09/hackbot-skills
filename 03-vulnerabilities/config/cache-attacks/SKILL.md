---
name: cache-attacks
description: Sub-skill of misconfig-hunt — web cache deception and web cache poisoning on in-scope hosts: unkeyed inputs, parameter cloaking, fat GET, cache-key disclosure; marker-only, non-destructive testing. Invoke when misconfig-hunt's cache pass needs the deep methodology.
---

# cache-attacks (sub-skill of `misconfig-hunt`)

**What**: two distinct bugs. *Deception*: private responses get cached and served to others (path confusion like `/account` vs `/account/x.css`). *Poisoning*: an unkeyed attacker input (header, param excluded from the cache key, fat-GET body) is stored and served to all users — XSS or worse if a gadget exists. Output: `outputs/vulns/<D>/cache-leads.json`.

## Scope guard

In-scope hosts only, few requests, harmless marker payloads only; never leave a poisoned entry live — verify, then let it expire or purge if you can. Respect rate limits.

## Run

1. Detect caching: `X-Cache`/`Age`/`CF-Cache-Status`/`X-Varnish` headers; cache a known page and re-request.
2. Deception: authenticated request to a private page, then a path variant (`/account/nonexistent.css`, `/account/..;/x.css`); check if cached; fetch the variant unauthenticated — private content = deception lead.
3. Poisoning: find unkeyed inputs on cacheable responses — `X-Forwarded-Host`, `X-Forwarded-For`, arbitrary params/headers (parameter cloaking per PortSwigger's Web Cache Entanglement paper), fat GET (body not in key).
4. Inject a unique harmless marker; re-request from a clean session/IP; marker served = poisoned.
5. Escalate only if a gadget exists (reflected XSS in cached page, script-src gadget) — otherwise report the primitive with limited impact.
6. Log every probe in `notes/`; hand leads to `misconfig-hunt`.

Methodology/papers: PortSwigger Web Cache Entanglement + Deception docs; details: `misconfig-hunt/reference.md`.
