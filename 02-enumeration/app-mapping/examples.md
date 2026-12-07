# app-mapping — Examples

Target `app.target.com` in scope, rate limit 20 rps.

## Example 1 — Crawl + cluster features

```bash
D=target.com
OUT=outputs/enumeration/$D
mkdir -p $OUT

katana -u "https://app.$D" -d 3 -jc -rate-limit 20 -silent -o $OUT/crawl.txt
httpx -l $OUT/crawl.txt -status-code -title -mc 200,401,403 -json -o $OUT/crawl-triaged.json

# feature clusters from API inventory + crawl
cat $OUT/api-endpoints.txt | rg -oE '/(api|rest)/[a-z0-9/_-]+' | cut -d/ -f3 | sort | uniq -c | sort -rn | tee $OUT/features.txt
```

## Example 2 — Role matrix probe

```bash
while read -r ep; do
  anon=$(curl -s -o /dev/null -w '%{http_code}' --max-time 8 "$ep")
  user=$(curl -s -o /dev/null -w '%{http_code}' -b 'session=user' --max-time 8 "$ep")
  echo "$ep anon=$anon user=$user"
done < <(head -40 $OUT/api-endpoints.txt) | tee $OUT/role-matrix.txt
# user=200 on an admin-* endpoint -> first lead for broken-authz
```

## Example 3 — One workflow graph (password reset) in flows.md

```
[GET /forgot] --enter email--> [POST /api/password/reset] --200 generic--> (email w/ token)
   v
[GET /reset?token=...] --form--> [POST /api/password/confirm] --200--> [GET /login]
Leads: token entropy? reuse? rate limit on confirm? user-enum via response diff?
```

Write `app-map.md` (features, roles, services, flows summary) + `app-map.json` with ranked first **Leads** (lead schema, DESIGN.md); log in `notes/session-<date>.md`.
