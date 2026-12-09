# FLOW — How an agent orchestrates the phases

The phases form a DAG. Each skill declares its **Inputs** (files from earlier phases)
and **Outputs** (files consumed downstream). An agent runs phases in order, one skill
at a time, and lets the output contracts carry the context — no re-fetching.

```
00-program-rules          scope-guard ──► outputs/program/<slug>/scope.json ─┐
                      policy-summarize ─► outputs/program/<slug>/checklist.json ┴─► enforced by every skill
                                    │
01-recon          passive-recon ──► outputs/recon/<D>/{passive-recon.json, ct-subdomains.txt}
                  subdomain-discovery ─► {subdomains-resolved.txt, live-hosts.txt/.json}
                  historical-recon ────► {archived-urls-*.txt, archived-params.txt, archived-js.txt}
                  js-analysis ─────────► {js-endpoints.txt, js-params.txt, js-secrets.txt, dom sinks}
                  tech-fingerprint ────► {tech-fingerprint.json}
                                    │
02-enumeration    app-mapping ────────► outputs/enumeration/<D>/{app-map.md/.json, role-matrix.json, flows.md, services.md, features.txt}
                  content-discovery ─► {discovered-paths.txt, sensitive-hits.txt}
                  param-mining ───────► {params-all.txt, params-per-endpoint.txt, fuzz-targets.txt}
                  api-enumeration ────► {api-endpoints.txt, api-specs.txt, api-unauth.txt}
                  port-surface ───────► {open-ports.txt, services.txt}
                                    │
03-vulnerabilities  one skill per family (see ROADMAP) ─► outputs/vulns/<D>/<class>-leads.json
                  (each declares its inputs from 01/02 outputs; sub-skills invoked by parents)
                                    │
04-reporting      triage-findings ──► outputs/report/<program>/triaged-findings.json
                  report-write ─────► outputs/report/<program>/<id>/{report.md, flow.md, evidence/}
                                    │
                              operator submits to the program
```

## Orchestration rules for the agent

1. **Always start with 00**: `scope-guard` (load policy → `scope.json`, custom headers,
   rate limits) then `policy-summarize` (→ checklist). Refuse anything out of scope.
2. **Apply `custom_headers` + `rate_limits` to every tool invocation**, all session.
3. Run 01 in order (passive → subdomains → historical → js → tech), then **loop**
   with `recon-loop` until fixpoint (each pass's results become the next seeds);
   each skill consumes the previous outputs. Append-only `notes/session-<date>.md` —
   never re-run a logged step.
4. Run 02 on `live-hosts.txt`; 03 consumes 01+02 outputs per each skill's Inputs line;
   leads use the lead schema (DESIGN.md: score, auth_required, confidence, next_skill).
5. Run 04: triage all leads → confirmed findings get a report folder with evidence
   (requests/responses as MD + screenshots) and an ASCII `flow.md`.
6. If a phase produces nothing new, log the dead end in `notes/` and move on — do not loop.

## Context sharing between sessions and agents

The repo copy (one per program) **is** the shared context — the file system is the
message bus between agents and sessions:

```
outputs/program/<slug>/scope.json + checklist.json   ← program truth (scope-guard, headers, rate limits)
outputs/recon|enumeration|vulns|report/<target>/…    ← machine-readable artifacts (contracts)
notes/session-<date>.md                              ← append-only human log (what was tried, dead ends)
```

**Session resume protocol** (any agent starting work on a program):

1. Load `outputs/program/<slug>/scope.json` + `checklist.json` (re-run `scope-guard` if
   `scope_date` changed — the policy may have been updated).
2. `ls -R outputs/` + read the tail of `notes/session-*.md` → know what is already covered.
3. Load the latest cumulative artifacts: `live-hosts.txt`, `api-endpoints.txt`,
   `params-all.txt`, `app-map.json`, all `*-leads.json`, `triaged-findings.json`.
4. Continue from the highest phase that has outputs; never re-run a step already logged
   in `notes/` ("never re-fetch covered ground").

**Between sub-agents**: the parent hands over **file paths** (the contracts above), never
raw context; each sub-agent writes its own `outputs/…` files and appends to `notes/`; the
parent merges `*-leads.json`. An optional database (ARCHITECTURE.md capabilities) can
later mirror `outputs/` for querying, but files remain the source of truth.
