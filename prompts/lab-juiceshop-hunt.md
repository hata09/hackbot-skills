# Lab hunt prompt — OWASP Juice Shop (single host, all skills)

Paste into the agent (Vibe) session at the root of the `juice-shop` repo copy.

---

Run a full end-to-end hunt on the local lab **OWASP Juice Shop at http://127.0.0.1:3000**
using ALL skills in this repo. Lab scope is declared in
`outputs/program/juice-shop/scope.json` (in_scope: 127.0.0.1:3000, localhost:3000;
custom User-Agent; generous local rate limits). Rules: every action passes the scope
check against scope.json; append-only `notes/session-<date>.md`; never re-run a logged
step; secrets redacted; benign PoC payloads only; own test accounts only.

Do IN ORDER:

1. **session-resume** → session brief; verify `outputs/recon/127.0.0.1:3000/live-hosts.txt`.
2. **tech-fingerprint** on the live host → `outputs/recon/127.0.0.1:3000/tech-fingerprint.json`.
3. **app-mapping** → `outputs/enumeration/127.0.0.1:3000/{app-map.json, role-matrix.json, flows.md, services.md, features.txt}`.
4. **content-discovery → param-mining → api-enumeration** (+ api-spec-hunt) — Juice Shop's
   `/api/*` and `/rest/*` are the rich surface; look for swagger/openapi.
5. **Spawn parallel hunter sub-agents** (`agents/vuln-hunter-agent.md`, one task envelope
   in `tasks/pending/` per family → `doing/` → `done/`), each writing ONLY its own
   `outputs/vulns/127.0.0.1:3000/<family>-leads.json` (lead schema, DESIGN.md):
   - `xss`: reflected-xss + dom-xss + stored-xss + prototype-pollution + websocket-xss
   - `injection`: sqli + nosqli + command-injection + path-traversal + xxe + deserialization
   - `access-control`: idor-hunt + broken-authz + 403-bypass + csrf
   - `authentication`: broken-auth + jwt-attacks + captcha-bypass + oauth
   - `ssrf`: ssrf-hunt · `file-upload`: upload-bypass
   - `business-logic`: logic-flaws + race-conditions
   - `config`: misconfig-hunt + cache-attacks + request-smuggling + host-header
   - `api`: graphql-attacks (if a GraphQL endpoint exists) · `disclosure`: info-leak
6. **triage-findings** — merge all `*-leads.json` by id, re-run each PoC yourself, drop
   FP/duplicates/out-of-scope, CVSS v4.0 + CWE + severity → `outputs/report/juice-shop/triaged-findings.json`.
   Then run the **fp-review** pass (`prompts/fp-review.md`): reproducibility, root-cause
   dedupe, environmental artifacts, evidence quality, forbidden techniques.
7. **chain-hunt** on the confirmed findings — for each one ask "what does this unlock?",
   build ASCII attack-path graphs (`outputs/vulns/127.0.0.1:3000/chains.md` +
   `chain-leads.json`), prove only the last link, severity = end-of-chain impact.
   Then **chain-discovery**: deep per-finding reflection + search of public writeup/exploit
   corpora (HackTricks, PayloadsAllTheThings, H1 disclosed reports, CVEs matching the
   fingerprinted stack) to find chains nobody proposed; validate link-by-link feasibility
   (in scope? technique allowed? reachable?) → `chain-discovery.md` + `discovered-chains.json`.
8. **report-write + evidence-capture** per confirmed finding (incl. chains) →
   `outputs/report/juice-shop/<id>/{report.md, flow.md, evidence/NN-request.md, NN-response.md, NN-*.png}`.

Compare against Juice Shop's own challenge list (GET /api/Challenges/) at the end and
report: phases counts, confirmed findings by severity, challenges solved, report paths.
Log every phase in `notes/session-<date>.md`.
