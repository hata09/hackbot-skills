---
name: nosqli
description: Find NoSQL injection on in-scope apps (MongoDB et al.) — operator injection via JSON bodies or query params ($ne/$gt/$regex/$where/$in), auth bypass, blind boolean extraction. Use when the task mentions "NoSQL injection", "MongoDB", "$ne", "$regex", "operator injection".
---

# nosqli

Where SQLi uses quotes, NoSQLi uses operators: if user input lands in a query object, sending `{"$ne": null}` instead of a string changes the logic — classic auth bypass (`{"username":"admin","password":{"$ne":null}}`). Two injection styles: query-param style (`login[$ne]=x`) when the backend parses PHP-style arrays, and JSON-body style (`{"$gt":""}`) when the API takes JSON. Detection: boolean-blind (true/false payloads diffing responses), error differences, and time-based via `$where` (only where allowed — often disabled). Extraction is boolean/blind char-by-char with `$regex`/`$in`. Confirm with a manual curl before any automation (nosqlmap exists but is noisy).

## Scope guard

Load `scope.json` via `scope-guard`; in-scope hosts only, rate limits + custom headers. Own accounts only; read-only proof (auth bypass on your own test account, boolean extraction of a known field) — no data dumps. `$where` JS injection: only if the policy allows (it executes server-side JS) — prefer `$regex`.

## Run

1. Inputs: `params-all.txt`, `api-endpoints.txt` — login/search/filter/sort params are prime candidates; check `tech-fingerprint.json` for MongoDB/Redis/CouchDB hints.
2. Probe style A (query params): `?username=admin&password[$ne]=x`, `password[$gt]=`, `login[$regex]=^a`.
3. Probe style B (JSON body): `{"username":"admin","password":{"$ne":null}}`, `{"$gt":""}`, `{"$regex":"^a"}`.
4. Auth bypass goal: get a 200/302 or a session as a known user (use a test account name, e.g. `admin` only if such a test exists — otherwise prove with your own second account).
5. Blind extraction: boolean pairs (`$eq` known value vs not) → content/status diff; `$regex` char-by-char for field values; `$in` with wordlists.
6. Rank **Leads** (endpoint, param, style, payload, proof, severity_hint) in report + JSON.

## Outputs

Under `outputs/vulns/<D>/`: `nosqli-candidates.txt`, `nosqli-leads.json` (`[{ "endpoint", "param", "style": "param|json", "payload", "proof", "severity_hint" }]`), `nosqli.md` (with Leads); append to `notes/`.

**Feeds**: confirmed leads → `04-reporting/triage-findings`. Details: `reference.md`; examples: `examples.md`.
