# Bug bounty program hunt prompt (fill the blanks, then hand to the agent)

Use AFTER `prompts/program-onboarding.md` has produced
`outputs/program/<slug>/scope.json` + `checklist.json`. One repo copy per program.

---

We are engaged on the bug bounty program **<PROGRAM_NAME>** (policy: **<POLICY_URL>**).
Scope, custom headers (mandated User-Agent / identifying header) and rate limits are in
`outputs/program/<slug>/scope.json`; the operational checklist is in `checklist.json`.
My handle: **<HANDLE>**. Contact for reports: **<CONTACT_EMAIL>**.

Hard rules, all session: (1) every single action passes the scope check against
scope.json — out-of-scope line always wins over wildcards, refuse and ask me when unsure;
(2) apply custom_headers + rate_limits to every tool call, back off on 429/503;
(3) forbidden techniques from checklist.json are never used; (4) notes/ append-only,
never re-run logged steps; (5) secrets redacted, own test accounts only, benign PoCs;
(6) when N agents run in parallel, each gets global_rps/N.

Run the pipeline per FLOW.md:

1. **session-resume** → session brief (what's done, open leads, dead ends).
2. **Phase 01 recon** with **recon-loop** until fixpoint (passive-recon →
   subdomain-discovery(+bruteforce if allowed) → historical-recon(+deep-mine) →
   js-analysis(+secret-hunt) → tech-fingerprint → loop new seeds until nothing new).
3. **Phase 02**: app-mapping → content-discovery → param-mining(+fuzzing if allowed) →
   api-enumeration(+spec-hunt) → port-surface (only if the policy allows scanning).
4. **Phase 03 hunters**, one sub-agent per family via `agents/vuln-hunter-agent.md` +
   `tasks/` envelopes, each writing only its own `outputs/vulns/<D>/<family>-leads.json`:
   xss (reflected/dom/stored/proto-pollution/websocket), injection (sqli/nosqli/cmd/
   traversal/xxe/deserialization), access-control (idor/authz/403/csrf),
   authentication (broken-auth/jwt/captcha/oauth), ssrf, file-upload,
   business-logic (+race-conditions), config (misconfig/cache-attacks/request-smuggling/
   host-header), api (graphql-attacks), disclosure (info-leak).
5. **triage-findings** on merged leads (re-run PoCs, dedupe by root cause, scope+policy
   check, CVSS v4.0 + CWE + severity vs bounty table), then the **fp-review** pass
   (`prompts/fp-review.md`): reproducibility, root-cause dedupe, environmental artifacts,
   evidence quality, forbidden techniques.
6. **chain-hunt** on confirmed findings — foothold→pivot reasoning, attack-path graphs
   (`outputs/vulns/<D>/chains.md` + `chain-leads.json`), last-link-only PoC, severity =
   end-of-chain impact. Then **chain-discovery** — deep per-finding reflection + public
   writeup/exploit corpus search (HackTricks, PayloadsAllTheThings, H1 reports, CVEs for
   the fingerprinted versions) to discover unproposed chains; link-by-link feasibility
   validation → `outputs/vulns/<D>/chain-discovery.md` + `discovered-chains.json`.
7. **report-write + evidence-capture** per confirmed finding (incl. chains) →
   `outputs/report/<slug>/<id>/{report.md, flow.md, evidence/}` — submission-ready.

Deliver at the end: summary of scope in force, phases completed, confirmed findings by
severity with report paths, open questions for me, and next recommended steps.
