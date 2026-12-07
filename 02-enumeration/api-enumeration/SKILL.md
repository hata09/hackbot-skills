---
name: api-enumeration
description: Map the API surface of in-scope hosts — collect API endpoints from JS/archives, fuzz API routes (httparchive wordlists, version/prefix variation), find OpenAPI/Swagger specs and GraphQL endpoints (sub-skill api-spec-hunt), and flag unauthenticated endpoints. Use when the task mentions "API enumeration", "REST API", "OpenAPI", "swagger", "GraphQL", "API endpoints", "api inventory".
---

# api-enumeration

Modern apps are APIs with a UI on top: the most interesting logic (and most bugs — BOLA, mass assignment, authz) sits behind `/api/...` routes that are often undocumented and unversioned. The map is built from three directions: endpoints already extracted from JS/archives, routes fuzzed with API-specific wordlists (httparchive), and spec files (openapi.json, swagger, /docs, GraphQL introspection) that hand you the entire schema at once. Then probe method and auth variation: POST-only endpoints that answer GET, and 200s where others get 401/403, are prime leads.

## Scope guard

Load `scope-guard` first; in-scope hosts only (inputs: `outputs/recon/<D>/live-hosts.txt`, `js-endpoints.txt`; `outputs/enumeration/<D>/discovered-paths.txt`).

## Run

1. Log scope in `notes/`; seed `api-endpoints.txt` from `js-endpoints.txt` + archived URLs matching `(api|rest|graphql|v[0-9]|json|ajax|internal|mobile|backend)`.
2. Fuzz API routes with httparchive/raft API wordlists on api-ish hosts (`-mc 200,201,204,301,302,401,403 -ac`) → merge into `api-endpoints.txt`.
3. Version/prefix variation: `/api/v2`, `/api/internal`, `/api/private`, `/api/beta`, `/graphql`, `/graphiql`.
4. Spec hunt (swagger/openapi/GraphQL/Postman) → delegate to `api-spec-hunt` → `api-specs.txt`, `graphql-endpoints.txt`.
5. Liveness + auth triage with httpx: `api-unauth.txt` = 200 where the base host 401/403s; method variation (GET on POST endpoints).
6. Rank **Leads** (undocumented endpoints, unauth 200s, leaked specs, introspection enabled) in report + JSON.

## Outputs

Under `outputs/enumeration/<D>/`: `api-endpoints.txt`, `api-specs.txt`, `graphql-endpoints.txt`, `api-unauth.txt`, `api-inventory.md` (with Leads), `api-inventory.json`; append to `notes/`.

**Feeds**: `access-control/idor-hunt`, `business-logic/logic-flaws`, `authentication/broken-auth` — all consume the API inventory. Tool install/usage: `reference.md`; concrete runs: `examples.md`.
