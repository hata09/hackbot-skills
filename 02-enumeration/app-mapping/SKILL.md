---
name: app-mapping
description: Understand how the in-scope application actually works — features, user roles, business workflows, data flows, and the links between its services (frontend → API → DB → third parties) — by crawling and reading its traffic, then produce an app map with ASCII flow graphs and the first leads. Use when the task mentions "app mapping", "understand the application", "business flows", "roles", "data flow", "service map", "how the app works".
---

# app-mapping

Before attacking, know what the app *does* and *moves*: its features, the roles that use them, the workflows that matter (login, checkout, password reset, admin), and which services talk to which (SPA → API → DB → payment/SSO/webhooks). The map is built from what recon/enumeration already produced — crawled pages and forms (katana), JS endpoints, API inventory, tech fingerprint, sitemap/robots — plus targeted manual browsing of the key flows. The output is a per-role endpoint matrix and ASCII flow graphs per workflow; the first leads fall out of it: sensitive flows, admin-only features reachable by guessing, third-party integrations, and data sinks (where PII goes).

## Scope guard

Load `scope.json` via `scope-guard`; in-scope hosts only, within rate limits and custom headers. Crawl politely (low depth/rate); use your own test accounts for authenticated flows.

## Run

1. Inputs: `outputs/recon/<D>/live-hosts.txt`, `js-endpoints.txt`, `outputs/enumeration/<D>/api-endpoints.txt`, `discovered-paths.txt`, `tech-fingerprint.json`.
2. Crawl key hosts with katana (`-jc` forms, `-d 3`, low rate) → pages, forms, inputs per URL → `crawl-forms.txt`.
3. Feature inventory: cluster endpoints by path prefix (`/api/users`, `/api/orders`, `/admin/...`) → `features.txt` with a one-line guess of each feature's purpose.
4. Role matrix: for each feature, probe as anonymous / normal user / (if you have one) elevated test account → `role-matrix.json` (feature × role → allowed?).
5. Workflow graphs: pick the money/identity flows (login, register, password reset, checkout/payment, profile/PII, admin actions, uploads, exports); for each, draw an ASCII graph in `flows.md`: page → action → request (endpoint+method+params) → response/state change → next page. Note the services involved (auth service, payment provider, webhook URLs, S3).
6. Service map: from tech-fingerprint + response headers + JS (third-party domains: analytics, SSO, CDN, webhooks) → `services.md` (who talks to whom).
7. First leads: unauth-reachable sensitive flows, admin features, password-reset flow, payment tampering surface, third-party trust boundaries, PII sinks → ranked with the lead schema (DESIGN.md).

## Outputs

Under `outputs/enumeration/<D>/`: `crawl-forms.txt`, `features.txt`, `role-matrix.json`, `flows.md` (ASCII per workflow), `services.md`, `app-map.md` (the full map + ranked first **Leads**), `app-map.json`; append to `notes/`.

**Feeds**: all `03-vulnerabilities/*` (the role matrix and flows tell each hunter where to test — e.g. `broken-auth` on the reset flow, `logic-flaws` on checkout). Tool details: `reference.md`; examples: `examples.md`.
