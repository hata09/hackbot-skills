# param-fuzzing — Examples

Precondition (from `param-mining`): active fuzzing allowed on `app.target.com` at ≤20 req/s.

## Example 1 — arjun batch on chosen endpoints

```bash
D=target.com
OUT=outputs/enumeration/$D

cat > /tmp/chosen.txt <<EOF
https://app.$D/search
https://app.$D/api/users
https://app.$D/account/profile
https://app.$D/download
https://app.$D/admin/login
EOF

arjun -i /tmp/chosen.txt -m GET,POST --stable -t 10 -d 5 -o $OUT/params-hidden.json 2>/dev/null
jq -r '.[] | "\(.url) -> \(.params | join(","))"' $OUT/params-hidden.json 2>/dev/null | tee $OUT/params-hidden.txt
```

## Example 2 — x8 confirmation pass

```bash
x8 -u "https://app.$D/api/users" -w ~/wordlists/burp-parameter-names.txt \
  -o /tmp/x8.txt --output-json 2>/dev/null
jq -r '.[].parameters[]? | .name' /tmp/x8.txt 2>/dev/null | sort -u >> $OUT/params-hidden.txt

# manual confirmation of one finding
curl -s -o /dev/null -w 'without: %{http_code} %{size_download}\n' "https://app.$D/api/users"
curl -s -o /dev/null -w 'with debug: %{http_code} %{size_download}\n' "https://app.$D/api/users?debug=1"
```

Log endpoints fuzzed, rate, and confirmed params in `notes/session-<date>.md`; `params-hidden.txt` merges into `params-all.txt` in the parent skill.
