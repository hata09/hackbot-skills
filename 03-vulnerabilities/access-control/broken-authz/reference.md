# broken-authz — Reference: privileged-surface patterns, role tampering, OWASP mapping

Load on demand. Maps to OWASP Top 10 A01 (2025) "Broken Access Control" + OWASP WSTG "Testing for Bypassing Authorization Schema" (AUTHZ-01..05).

## Privileged-surface patterns

- Paths: `/admin`, `/staff`, `/manage`, `/internal`, `/moderator`, `/api/admin/*`, `/api/v1/users/manage`, `/debug`, `/export`, `/impersonate`
- Verbs: PUT/PATCH/DELETE on resources (function-level checks often only on GET)
- Actions: approve, refund, ban, delete, role-change, export, impersonate

## Role tampering vectors

- JSON body fields: `role`, `roles[]`, `is_admin`, `is_staff`, `permissions`, `tenant_id`, `account_type`
- Cookies: base64/JSON role cookies (decode, modify, replay — do NOT forge signed/encrypted values unless policy allows)
- JWT: decode (`jwt.io` / `jwt_tool`); test `alg: none` only if the program permits active auth attacks; flip `role`/`scope` claims and re-sign ONLY with a key you legitimately hold (test accounts)
- Headers: `X-User-Role`, `X-Forwarded-Role` (rarely honored, cheap to try)

## Expected-vs-got matrix (record every probe)

| Request | Anonymous | Low-priv user | Expected | Got | Verdict |
|---|---|---|---|---|---|
| GET /admin | 401/302 | 200 | 403/302 | 200 | **vertical escalation** |
| DELETE /api/orders/2077 | 401 | 200 | 403 | 200 | **function-level missing** |

## Bypass variants for existing 403s

`//admin`, `/admin/`, `/admin.`, `/ADMIN`, `/admin%2f`, `/%2e/admin`, `;/admin`, trailing dot on host — cheap, log results.

## Tools

Burp Repeater/Autorize for role-swap replay; ffuf for path variants (`-x` none, `-mc 200,403`); jwt_tool (pip) for JWT decode/analysis; curl for manual confirmation.

## Best-in-field reading

See `../../RESOURCES.md` (access-control section).
