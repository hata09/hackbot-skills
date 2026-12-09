# scope-guard — Reference: policy structure, scope schema, matching rules

Load on demand.

## Where policies live

- HackerOne: `https://hackerone.com/<program>/policy` (structured scope table + policy text; safe harbor section).
- Bugcrowd: `https://bugcrowd.com/<program>/` — targets table with "In scope / Out of scope" per asset.
- Intigriti / YesWeHack / HackerOne Europe: program page → scope section; also private programs via invitation links.
- Operator may also hand a local file (PDF/MD/JSON export) — read it directly.
- Machine-readable: HackerOne API `https://api.hackerone.com/v1/hackers/programs/<handle>` (needs API creds — optional).

## scope.json schema

```json
{
  "program": "target-program",
  "policy_url": "https://hackerone.com/target-program/policy",
  "scope_date": "2025-01-15",
  "in_scope": [
    { "asset": "target.com", "type": "domain", "note": "" },
    { "asset": "*.target.com", "type": "wildcard", "note": "excludes third-party-hosted subs" }
  ],
  "out_of_scope": ["target.com/blog", "docs.target.com"],
  "exclusions": ["Hosted on AWS S3 / third-party CDN"],
  "rate_limits": {
    "global_rps": 50,
    "scanner_rps": 10,
    "per_host_rps": 5,
    "burst": 20,
    "note": "no automated scanners above 10 rps; back off on 429/503"
  },
  "custom_headers": {
    "User-Agent": "BountyHunter Research (contact: you@example.com)",
    "X-BugBounty": "yourhandle"
  },
  "forbidden_techniques": ["DoS", "social engineering", "physical", "malware", "scanner-only reports"],
  "testing_rules": { "accounts": "create your own; no test-account credentials shared" },
  "safe_harbor": "good-faith testing per policy section X",
  "loaded_at": "ISO-8601"
}
```

## Host-matching decision rules (apply in order)

1. **Exact match** against an in-scope asset → in scope.
2. **Wildcard match**: host matches `*.target.com` (any depth) → in scope, UNLESS step 3 hits.
3. **Exclusions / out-of-scope always win**: if the host or its path matches `out_of_scope`, an exclusion note (e.g. "subdomains hosted by third parties"), or resolves to a third-party service (CDN, SaaS), → OUT of scope. When unsure whether a subdomain is third-party-hosted, treat as out until confirmed.
4. **IP ranges / mobile apps / other asset types**: match per their own rules.
5. **No match** → refuse the action and ask the operator. "Not listed" = out of scope by default.

Wildcard semantics to record explicitly: does `*.target.com` include `a.b.target.com` (multi-level)? Is `target.com` itself included? Some programs scope only `*.target.com` and exclude the apex — read the policy line carefully and note the interpretation in `scope.md`.

## Test accounts & sessions — `outputs/program/<slug>/accounts.json`

When accounts already exist (self-registered earlier, or provided by the program),
they live in ONE local file per program copy: `outputs/program/<slug>/accounts.json`.
`outputs/` is gitignored, so credentials never enter git — the file is local-only.

```json
{
  "accounts": [
    { "role": "user",  "email": "hunter-a@lab.example", "password": "...", "note": "self-registered" },
    { "role": "admin", "email": "hunter-b@lab.example", "password": "...", "note": "self-registered via admin registration bug" }
  ],
  "sessions": "NOT stored here — tokens/cookies are short-lived; re-login per session",
  "login": { "endpoint": "POST /rest/user/login", "body": {"email":"...","password":"..."} },
  "mfa": "TOTP secret stored per account only if the program allows 2FA testing"
}
```

Rules: every skill that needs auth reads this file (never hardcode creds in prompts
or notes); two accounts minimum for IDOR/CSRF/stored-XSS (A=injector, B=viewer);
passwords only ever for YOUR test accounts; redact them in all evidence and reports;
never store live session tokens in the repo — re-login at session start (store only the
login procedure). If the program provides official test credentials, record them the
same way with `"note": "provided by program"`.

## Program-mandated options (custom UA, headers, rate limits)

Some programs require specific traffic attributes — these live in `scope.json` and every tool run must apply them:

- `custom_headers` (e.g. mandated `User-Agent`, `X-BugBounty` handle header): apply to ALL requests — curl `-H`, ffuf `-H`, httpx `-H` (or `-ua` where supported), naabu/nuclei config, Burp match/replace rule.
- `rate_limits`: `global_rps` overall cap, `scanner_rps` for automated tools, `per_host_rps`, `burst`; map to tool flags: ffuf `-rate`, naabu `-rate`, httpx `-threads`/`-rate`, sqlmap `--threads` + delay, arjun `-t`/`-d`.
- On 429/503: back off immediately, log it, slow down.

## Enforcement mechanics

- Every other skill starts with: load `outputs/program/<slug>/scope.json`, match the target host per the rules above, refuse on no-match.
- Apply `custom_headers` and `rate_limits` to every tool invocation of the session.
- Log each check in `notes/session-<date>.md`: `host -> IN/OUT (rule)`.
- Scope checks are cheap; never skip them because "we checked before" — re-verify when the target host changes.

## Best-in-field reading

See `../RESOURCES.md`.
