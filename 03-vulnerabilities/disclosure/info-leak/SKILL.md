---
name: info-leak
description: Find sensitive data exposure on in-scope apps — secrets in JS/responses (from js-secret-hunt), exposed .git/source maps/backup files, verbose stack traces and error messages, internal hostnames/IPs in responses, API keys in public repos, and PII in responses. Use when the task mentions "info disclosure", "information leak", "exposed secrets", "stack trace", ".git exposure", "source map", "API key leak".
---

# info-leak

Everything the app leaks without a vulnerability "working" is disclosure: source maps that hand over the original code, `.git` directories that hand over history (and sometimes credentials), secrets sitting in JS bundles (from `js-secret-hunt`), stack traces with paths and versions, internal hostnames/IPs in headers and bodies, verbose errors that differ per input (user enumeration), and secrets committed to the org's public repos. The hunt combines the recon artifacts (js-secrets.txt, archived files, sensitive-hits.txt from content-discovery) with fresh probing: trigger errors deliberately, read headers/bodies for internal data, check source maps for every JS file. A leaked key is only reportable if it's live and in scope — validate through authorized means and redact values everywhere.

## Scope guard

Load `scope.json` via `scope-guard`; in-scope hosts only. Never exfiltrate or use leaked credentials — record type + location, redact values, and validate only through the program's authorized channels. Don't download other users' PII; prove with your own data.

## Run

1. Inputs: `outputs/recon/<D>/js-secrets.txt`, `outputs/enumeration/<D>/sensitive-hits.txt`, `discovered-paths.txt`, `archived-urls-filtered.txt`.
2. Exposed source: for every JS file in `js-files.txt`, try `<file>.map` and `//# sourceMappingURL=`; fetch maps, confirm they parse (they contain original sources + comments).
3. VCS dirs: `/.git/HEAD`, `/.git/config`, `/.svn/entries`, `/.hg/` — if 200, enumerate (git-dumper) and grep history for secrets (redacted).
4. Errors: trigger 500s (bad input, malformed JSON, huge values); collect stack traces — flag framework, version, absolute paths, SQL fragments, internal hostnames.
5. Response headers/bodies: `Server`/`X-Powered-By` versions (feeds tech-fingerprint), internal IPs, `Via`, debug params (`?debug`, `?verbose`), actuator/health endpoints leaking config.
6. Secrets: triage `js-secrets.txt` + grep live HTML/JS for `api[_-]?key`, tokens, internal URLs; check public GitHub/GitLab of the org for committed secrets (gitleaks/trufflehog on cloned public repos).
7. User enumeration: compare login/reset responses for existing vs not (timing + message diff) — note as low.
8. Rank **Leads** (class, location, what's exposed, severity_hint) in report + JSON.

## Outputs

Under `outputs/vulns/<D>/`: `infoleak-leads.json` (`[{ "class": "secret|source-map|vcs|stack-trace|internal-data|enum", "location", "detail", "proof", "severity_hint" }]`), `info-leak.md` (with Leads); append to `notes/`.

**Feeds**: confirmed leads → `04-reporting/triage-findings`. Details: `reference.md`; examples: `examples.md`.
