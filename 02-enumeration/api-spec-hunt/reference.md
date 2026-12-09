# api-spec-hunt — Tool reference

Install/usage for API spec & playground discovery. Load on demand.

## Prerequisites

- Go `>= 1.22`, `curl`, `jq`.

## Tool table

| Tool | Role | Install | Key usage |
|---|---|---|---|
| ffuf | Fuzz spec paths | see content-discovery | `ffuf -u https://api.target.com/FUZZ -w swagger-wordlist.txt -mc 200 -ac -rate 50 -o specs.txt` |
| jq | Parse OpenAPI/Swagger JSON | apt | `curl -s <spec-url> \| jq -r '.paths \| keys[]'`; GraphQL types: `jq -r '.data.__schema.types[].name'` |
| curl | GraphQL introspection POST | built-in | `curl -s -X POST https://app.target.com/graphql -H 'Content-Type: application/json' --data '{"query":"{ __schema { queryType { name } } }"}'` |

## Spec/playground wordlist (swagger.txt)

```
swagger.json
openapi.json
api-docs
api-docs.json
v2/api-docs
v3/api-docs
swagger-ui.html
swagger-ui/
docs
redoc
rapidoc
.well-known/openapi.json
graphql
graphiql
playground
api/graphql
api/docs
swagger/v1/swagger.json
```

## Practical notes

- **A valid spec = full API map**: extract `paths` + `parameters` + `securitySchemes` from openapi.json/swagger.json; merge paths into parent's `api-endpoints.txt`.
- **GraphQL introspection ON** is itself a lead (info disclosure); save the introspection result (redacted) and list query/mutation names.
- **GraphQL attack notes**: unauth introspection → full schema map; **alias batching** (`{ a1: x a2: x ... }` with hundreds of aliases) as resource-consumption lead (CVE-2024-39895 class); field suggestions (`__type` errors) to enumerate; try queries/mutations that take object IDs (BOLA in resolvers). One probe per technique, low volume.
- **Postman**: search archives + `*.postman.co` / `go.postman.co` URLs for the org's public collections — they often contain internal endpoints and tokens (redact!).
- One introspection POST per endpoint; keep request volume low.

## Best-in-field reading

See `../RESOURCES.md`.
