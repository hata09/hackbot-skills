# api-spec-hunt — Examples

Input: `outputs/recon/target.com/live-hosts.txt` (focus on api-ish hosts).

## Example 1 — Fuzz spec locations

```bash
D=target.com
OUT=outputs/enumeration/$D

cat > /tmp/swagger.txt <<EOF
swagger.json
openapi.json
api-docs
v2/api-docs
v3/api-docs
docs
redoc
.well-known/openapi.json
graphql
graphiql
EOF

while read -r h; do
  ffuf -u "$h/FUZZ" -w /tmp/swagger.txt -mc 200 -ac -rate 50 -t 10 -silent \
    | awk '{print $1}' >> $OUT/api-specs.txt
done < outputs/recon/$D/live-hosts.txt
sort -u $OUT/api-specs.txt -o $OUT/api-specs.txt
```

## Example 2 — Extract endpoints from a found spec

```bash
SPEC=$(head -1 $OUT/api-specs.txt)
curl -s "$SPEC" | jq -r '.paths | keys[]' | sed "s|^|$SPEC |" >> $OUT/spec-endpoints.txt
# merge into parent inventory
cut -d' ' -f2 $OUT/spec-endpoints.txt | sed "s|^|https://api.$D|" | anew $OUT/api-endpoints.txt
```

## Example 3 — GraphQL introspection check

```bash
for ep in https://app.$D/graphql https://api.$D/graphql https://api.$D/api/graphql; do
  resp=$(curl -s -m 8 -X POST "$ep" -H 'Content-Type: application/json' \
    -d '{"query":"{ __schema { queryType { name } mutationType { name } } }"}')
  echo "$resp" | jq -e '.data.__schema' >/dev/null 2>&1 && echo "$ep INTROSPECTION ON" | tee -a $OUT/graphql-endpoints.txt
done
```

Log specs/endpoints found in `notes/session-<date>.md`; files feed `api-enumeration` step 6.
