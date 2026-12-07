---
name: api-spec-hunt
description: Sub-skill of api-enumeration — find API specification and playground files (openapi.json, swagger.json, /docs, /redoc, /rapidoc, Postman collections) and GraphQL endpoints with introspection, on in-scope hosts. Invoke when api-enumeration needs the spec-level view of the API surface.
---

# api-spec-hunt (sub-skill of `api-enumeration`)

**What**: a leaked OpenAPI/Swagger spec or an introspectable GraphQL endpoint hands over the entire API schema — every route, param, and sometimes auth requirements — in one file. Output lands in the parent's `outputs/enumeration/<D>/api-specs.txt` and `graphql-endpoints.txt`.

## Scope guard

In-scope hosts only (input `live-hosts.txt` + api-ish hosts from `api-endpoints.txt`). Discovery requests are normal HTTP GETs — respect rate limits; GraphQL introspection is a single POST per endpoint.

## Run

1. Fuzz spec locations on each host: `ffuf -u https://HOST/FUZZ -w swagger-wordlist.txt -mc 200 -ac` (wordlist: swagger.json, openapi.json, api-docs, docs, redoc, rapidoc, v2/api-docs, .well-known/openapi.json...) → `api-specs.txt`.
2. Validate specs: `curl -s <spec-url> | jq` — extract `paths` → merge into parent's `api-endpoints.txt`.
3. GraphQL: probe `/graphql`, `/graphiql`, `/graphiql/`, `/api/graphql` with an introspection query POST; if enabled → `graphql-endpoints.txt` + note "introspection ON".
4. Postman/public collection exposure: search `*.postman.co`, postman echo URLs in archives.
5. Log specs found + endpoints extracted in `notes/`; hand files back to `api-enumeration` step 6.

Install/wordlists/commands: `api-enumeration/reference.md`.
