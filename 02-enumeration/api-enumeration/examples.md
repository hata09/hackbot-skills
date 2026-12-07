# api-enumeration — Examples

Inputs: `outputs/recon/target.com/live-hosts.txt`, `js-endpoints.txt`.

## Example 1 — Seed + fuzz API routes

```bash
D=target.com
R=outputs/recon/$D
OUT=outputs/enumeration/$D
mkdir -p $OUT

# seed from JS endpoints + archived URLs
grep -Ei '^/(api|rest|graphql|v[0-9])|/(api|graphql|internal|backend)' $R/js-endpoints.txt 2>/dev/null | sort -u > $OUT/api-endpoints.txt
grep -Ei 'https?://[^/]+/(api|graphql|v[0-9])[^" ]*' $R/archived-urls-inscope.txt 2>/dev/null | sed 's/?.*//' | sort -u >> $OUT/api-endpoints.txt

# fuzz API routes on the api host
ffuf -u https://api.$D/FUZZ -w ~/wordlists/httparchive_apiroutes.txt \
  -mc 200,201,204,301,302,401,403 -ac -rate 50 -t 20 -o /tmp/api-fuzz.txt
jq -r '.url' /tmp/api-fuzz.txt 2>/dev/null >> $OUT/api-endpoints.txt
sort -u $OUT/api-endpoints.txt -o $OUT/api-endpoints.txt
```

## Example 2 — Version/method variation + spec hunt (sub-skill)

```bash
# version/prefix variation from found routes
sed -E 's#/api/v[0-9]+#/api/v2#g; s#/api/#/api/internal/#g' $OUT/api-endpoints.txt | sort -u > /tmp/variants.txt
httpx -l /tmp/variants.txt -mc 200,401,403 -silent | anew $OUT/api-endpoints.txt

# spec hunt -> sub-skill api-spec-hunt (swagger/openapi/graphql)
ffuf -u https://api.$D/FUZZ -w ~/wordlists/swagger.txt -mc 200 -ac -rate 50 -o $OUT/api-specs.txt
```

## Example 3 — Unauth triage

```bash
httpx -l $OUT/api-endpoints.txt -mc 200 -fc 401,403 -status-code -silent | tee $OUT/api-unauth.txt
# method variation: GET on POST endpoints
while read -r ep; do curl -s -o /dev/null -w "%{http_code} GET $ep\n" -X GET "$ep"; done < <(head -30 $OUT/api-endpoints.txt)
```

Write `api-inventory.md` / `.json` with endpoint counts, specs found, unauth 200s, **Leads**; log in `notes/`.
