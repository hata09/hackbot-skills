# api-enumeration — Tool reference

Install/usage for API surface mapping. Load on demand.

## Prerequisites

- Go `>= 1.22`, Python 3, `curl`, `jq`.
- Inputs: `outputs/recon/<D>/live-hosts.txt`, `js-endpoints.txt`; `outputs/enumeration/<D>/discovered-paths.txt`.

## Tool table

| Tool | Role | Install | Key usage |
|---|---|---|---|
| ffuf | Fuzz API routes | see content-discovery | `ffuf -u https://api.target.com/FUZZ -w httparchive_apiroutes.txt -mc 200,201,204,301,302,401,403 -ac -rate 50` |
| kiterunner (kr) | API route scanner (Assetnote) | release binary github.com/Assetnote/kite | `kr scan https://api.target.com -w routes-large.kite -o kr.txt` |
| httpx | Liveness/status/method triage | see 01-recon | `httpx -l api-endpoints.txt -mc 200 -fc 401,403 -silent \| anew api-unauth.txt`; method variation: `curl -s -X GET <post-endpoint>` |
| jq | Parse OpenAPI specs | apt | `curl -s <spec> \| jq -r '.paths \| keys[]'` |
| graphql introspection | single POST | curl | `curl -s -X POST https://app.target.com/graphql -H 'Content-Type: application/json' -d '{"query":"{__schema{types{name}}}"}'` |

## Wordlists

- httparchive API routes: `httparchive_apiroutes_*.txt` (github.com/arkadiyt/httparchive apiroutes or danielmiessler SecLists `Discovery/Web-Content/api/`).
- Swagger/spec wordlist: `swagger.txt` (paths: `swagger.json`, `openapi.json`, `api-docs`, `docs`, `redoc`, `rapidoc`, `v2/api-docs`, `.well-known/openapi.json`) — details in sub-skill `api-spec-hunt`.
- Grep seeds for api-ish endpoints: `(api|rest|graphql|v[0-9]|json|ajax|endpoint|internal|private|admin|auth|user|token|session|sso|oauth|mobile|backend)`.

## Practical notes

- **OWASP API Security Top 10 (2023) checklist** — run per endpoint family: BOLA/IDOR on object ids; broken auth on login/token endpoints; **mass assignment** (PUT/PATCH with extra JSON props: `role`, `isAdmin`, `price`, `balance`); resource consumption (deep pagination, alias batching); function-level authz (admin routes as user); **improper inventory** (old `/api/v1` versions, `/internal`, `/debug`); unsafe consumption (SSRF via URL params).
- **Version/prefix variation**: from `/api/v1/x` derive `/api/v2/x`, `/api/internal/x`, `/api/private/x`, `/api/beta/x` — old versions often skip authz fixes.
- **Method variation**: try GET/OPTIONS/PUT on endpoints discovered as POST — 200-with-data on GET is a leak lead.
- **Unauth triage**: `httpx -mc 200 -fc 401,403` over the endpoint list; 200s where the app normally 401/403s are unauth-access leads.
- Spec discovery details: sub-skill `api-spec-hunt`.

## Best-in-field reading

See `../RESOURCES.md`.
