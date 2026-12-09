---
name: graphql-attacks
description: Attack GraphQL endpoints of in-scope apps beyond discovery (api-spec-hunt finds them) — introspection abuse, field-suggestion harvesting, alias/batch abuse to bypass rate limits, depth/complexity DoS, injection in resolvers, authz per-field checks. Use when the task mentions "GraphQL", "introspection", "alias batching", "GraphQL DoS", "graphiql".
---

# graphql-attacks

A GraphQL endpoint is a whole attack surface behind one URL. After `api-spec-hunt` finds the endpoint and (ideally) the schema: check introspection in production (full schema disclosure), field suggestions (`did you mean` leaks hidden fields), alias/batch abuse (N queries in one request bypasses per-request rate limits → credential stuffing / enumeration), depth & complexity (no limits → DoS via nested queries), per-field authz (query a field that should require a role), and injection inside resolvers (string args reaching SQL/NoSQL — handoff to sqli/nosqli payloads inside GraphQL args). Test with small, controlled queries; measure response time/size for DoS proof with minimal load.

## Scope guard

Load `scope.json` via `scope-guard`; in-scope GraphQL endpoints only, rate limits + custom headers apply. DoS tests: minimal depth/size that still shows unbounded cost — never actually degrade the service. Own accounts for authz-per-field tests.

## Run

1. Inputs: `api-specs.txt` / `graphql-endpoints.txt` from `api-enumeration` + `api-spec-hunt`; schema if introspection is on.
2. Introspection: `{"query":"{__schema{types{name fields{name}}}"}` — if full schema in prod → lead (info disclosure). Field suggestions: typo a field name, read `did you mean`.
3. Batching/aliases: `[{query A},{query B},...]` or aliased duplicates in one query → count results vs rate limit → rate-limit bypass lead.
4. Depth/complexity: nested self-join query; measure time/size growth; no limit → DoS lead (small proof).
5. Authz per field: as low-priv user, query admin-only fields from the schema → 200 with data = lead.
6. Injection in args: pass sqli/nosqli payloads as string args to list/search fields → handoff to sqli/nosqli.
7. Rank **Leads** (endpoint, class: introspection|batching|dos|authz|injection, proof, severity_hint) in report + JSON.

## Outputs

Under `outputs/vulns/<D>/`: `graphql-endpoints.txt`, `graphql-leads.json` (`[{ "endpoint", "class", "proof", "severity_hint" }]`), `graphql-attacks.md` (with Leads); append to `notes/`.

**Feeds**: confirmed leads → `04-reporting/triage-findings`. Details: `reference.md`; examples: `examples.md`.
