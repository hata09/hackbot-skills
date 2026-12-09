# Lab hunt prompt — OWASP Juice Shop (single host)

Paste this into the agent (Vibe) session at the root of the `juice-shop` repo copy.

---

Run a full end-to-end hunt on the local lab **OWASP Juice Shop at http://127.0.0.1:3000**,
using the skills in this repo. The lab scope is already declared in
`outputs/program/juice-shop/scope.json` (in_scope: 127.0.0.1:3000, localhost:3000;
custom User-Agent set; generous local rate limits). Rules: every action passes the
scope check against that scope.json; append-only `notes/session-<date>.md`; never
re-run a step already logged; secrets redacted; benign PoC payloads only.

Do this IN ORDER:

1. **session-resume** — load scope.json + checklist, scan `outputs/` and `notes/`,
   write `outputs/report/juice-shop/session-brief-<date>.md`. Confirm live-hosts seed:
   `outputs/recon/127.0.0.1:3000/live-hosts.txt` contains `http://127.0.0.1:3000`.
2. **tech-fingerprint** on the live host → `outputs/recon/127.0.0.1:3000/tech-fingerprint.json` + `.md`.
3. **app-mapping** → `outputs/enumeration/127.0.0.1:3000/{app-map.json, app-map.md, role-matrix.json, flows.md, services.md, features.txt}`.
   Crawl with katana (depth 3, forms, low rate). Map login/register/reset/basket/checkout/profile/admin flows as ASCII graphs.
4. **content-discovery** → `discovered-paths.txt`, `sensitive-hits.txt` (robots, sitemap, .git, backups) with ffuf/feroxbuster + SecLists at lab-safe rate.
5. **param-mining** → `params-all.txt`, `params-per-endpoint.txt`, `fuzz-targets.txt` (merge archived + JS params; arjun if installed).
6. **api-enumeration** → `api-endpoints.txt`, `api-specs.txt` (swagger/openapi hunt), `api-unauth.txt` (200 where 401/403 expected). Juice Shop's `/api/*` and `/rest/*` are the rich surface.
7. **Spawn 4 parallel hunter sub-agents**, one per family, each using `agents/vuln-hunter-agent.md`
   with its task envelope in `tasks/pending/` → move to `doing/` while running → `done/`:
   - `xss` (reflected-xss + dom-xss)
   - `injection` (sqli + command-injection)
   - `access-control` (idor-hunt + broken-authz)
   - `config` (misconfig-hunt + cache-attacks if a cache is present)
   Each writes ONLY its own `outputs/vulns/127.0.0.1:3000/<family>-leads.json`
   (lead schema from DESIGN.md: id, score, auth_required, confidence, evidence, next_skill).
8. **triage-findings** — merge all `*-leads.json` by id, re-run each PoC yourself,
   drop FP/duplicates/out-of-scope, CVSS v4.0 + CWE + severity → `outputs/report/juice-shop/triaged-findings.json`.
9. **report-write + evidence-capture** for each confirmed finding →
   `outputs/report/juice-shop/<id>/{report.md, flow.md, evidence/NN-request.md, NN-response.md, NN-*.png}`.

Finish with a summary: counts per phase, confirmed findings with severity, and where
the reports live. Log every phase in `notes/session-<date>.md`.
