---
name: scope-guard
description: Load the bug bounty program's policy (URL or file given by the operator), extract its scope — in-scope assets, wildcards, exclusions, rate limits, forbidden techniques — into a machine-readable scope.json, and enforce it on every action: any target not explicitly in scope is refused. Use at the start of EVERY session, before any other skill, when the task mentions "scope", "program rules", "policy" or "in-scope".
---

# scope-guard

The program's policy is the binding text — everything else is interpretation. Load it once per session from the operator-provided URL or file, extract the scope into `outputs/program/<slug>/scope.json`, keep it in context, and check every target against it before acting. An out-of-scope line always wins over a wildcard; a third-party-hosted subdomain is out of scope even under `*.target.com`. When in doubt: refuse and ask the operator. No exceptions, no "just this once".

## Run

1. Get the policy URL/file from the operator (never guess a program). Fetch/read it; record the policy version/date and source URL.
2. Extract into structured form: program slug, in-scope assets (domain / URL / wildcard `*.x` / IP range / mobile app, each with eligibility notes), out-of-scope list, exclusions, rate limits (global/scanner/per-host rps + burst), **program-mandated custom headers (User-Agent, identifying headers)**, forbidden techniques (DoS, automated-scanner caps, social engineering, physical), testing rules (test accounts), safe harbor, disclosure rules. Every tool run of the session must apply the custom headers and respect the rate limits.
3. Write `scope.json` (machine-readable) + `scope.md` (human-readable summary) — schemas in `reference.md`.
4. Enforcement from now on: before ANY action on a host, match it against `scope.json` using the decision rules in `reference.md` (exact match → wildcard → exclusions → refuse). Log each scope check in `notes/session-<date>.md`.
5. If scope changes mid-session (program updates the policy), re-run this skill and note the new scope date.

## Outputs

Under `outputs/program/<slug>/`: `scope.json` (`{ "program", "policy_url", "scope_date", "in_scope": [...], "wildcards": [...], "out_of_scope": [...], "exclusions": [...], "rate_limits": {...}, "forbidden_techniques": [...], "testing_rules": {...}, "safe_harbor": "...", "loaded_at" }`), `scope.md`; append to `notes/`.

**Consumed by**: every other skill's scope guard — they read `scope.json` and refuse anything not matching. Tool/parsing details: `reference.md`; concrete examples: `examples.md`.
