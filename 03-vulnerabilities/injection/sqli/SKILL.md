---
name: sqli
description: Find and confirm SQL injection on in-scope endpoints — error-based, UNION, boolean-blind, time-based, OOB — starting from parameter inventories, with WAF-aware payloads and sqlmap only after manual confirmation. Use when the task mentions "SQL injection", "SQLi", "blind SQLi", "sqlmap", "database error".
---

# sqli

SQLi lives in every parameter that reaches a query — search boxes, IDs, sort/order, cookies, headers. The methodology is progressive and evidence-driven: first detect (quote the input, watch for DB errors or differential responses), then fingerprint the DBMS, then choose the extraction channel the app actually reveals — UNION/error in-band, boolean-blind (content diff), time-blind (SLEEP/BENCHMARK), or OOB via Burp Collaborator/DNS callback. Automate with sqlmap only after a manual confirmation, and always prefer boolean/low-and-slow techniques on production targets — destructive UNION/stacked queries can corrupt data and void safe harbor.

## Scope guard

Load `scope.json` via `scope-guard`; in-scope hosts only, within rate limits. Read-only proof preferred (boolean/time/UNION SELECT); no stacked queries, no `DROP`/`UPDATE` — data integrity is safe-harbor territory. WAF-aware, throttled payloads.

## Run

1. Inputs: `outputs/enumeration/<D>/params-all.txt`, `api-endpoints.txt`, `fuzz-targets.txt` — every parameter is a candidate; prioritize search/sort/id/filter params.
2. Detection: inject `'` / `"` / `\` / `)` per param; watch for 500s with DB error strings, or differential content/length. Record WAF behavior (blocked vs error) — it shapes bypasses.
3. Fingerprint DBMS via error messages or `AND 1=1/1=2` boolean pairs; note quote style and comment syntax (`--`, `#`, `/* */`).
4. Choose channel: UNION (column count via `ORDER BY n` / `UNION SELECT NULL...`), boolean-blind (`AND 1=1` vs `AND 1=2` content diff), time-blind (`SLEEP(5)` conditional), OOB (Collaborator). Extract minimal proof: DB version, current user, table names — not full dumps.
5. WAF bypasses when blocked: comments `/**/`, case variation, URL/double-URL encoding, whitespace alternatives (`%09`, `+`), `AND`→`&&` where applicable.
6. sqlmap after manual confirm: `sqlmap -r req.txt --technique=BT --dbs --batch`, tampers (`space2comment`, `between`) as needed, `--threads` low.
7. Rank **Leads** (endpoint, param, channel, DBMS, proof) in report + JSON.

## Outputs

Under `outputs/vulns/<D>/`: `sqli-candidates.txt`, `sqli-leads.json` (`[{ "endpoint", "param", "channel": "error|union|boolean|time|oob", "dbms", "proof", "severity_hint" }]`), `sqli.md` (with Leads); append to `notes/`.

**Feeds**: confirmed leads → `04-reporting/triage-findings`. Details: `reference.md`; examples: `examples.md`.
