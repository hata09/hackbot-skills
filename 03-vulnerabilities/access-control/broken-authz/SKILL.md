---
name: broken-authz
description: Test broken authorization beyond IDOR — vertical/horizontal privilege escalation, function-level access control (force browsing to admin/staff endpoints as a normal user), role tampering, and missing checks on API verbs. Use when the task mentions "privilege escalation", "broken authorization", "function-level access control", "admin panel as user", "role tampering", "BFLA".
---

# broken-authz

Authorization failures are broader than object references: the app may enforce *authentication* everywhere but *authorization* almost nowhere. The mindset is "deny by default, least privilege both horizontally and vertically" — test the inverse: as a normal user, force-browse to admin/staff URLs (from content discovery and archives), call admin API endpoints directly, tamper role/permissions fields in requests and JWTs (without cracking signatures — just flip claims and re-sign with none/alg confusion only if policy allows), and hit state-changing verbs (PUT/DELETE/PATCH) that the UI never exposes. A 200 or 403-with-data on a privileged function is the bug; 404 often means the route exists but is filtered — try case/encoding variants.

## Scope guard

Load `scope.json` via `scope-guard`; in-scope hosts only, within rate limits. Test only with your own accounts/roles; never perform destructive actions on real data (prefer read-only proof: GET admin data, not DELETE).

## Run

1. Inputs: `outputs/enumeration/<D>/discovered-paths.txt`, `api-endpoints.txt`, `sensitive-hits.txt`, archived admin-ish paths from `outputs/recon/<D>/archived-urls-filtered.txt`.
2. Build the privileged-surface list: paths/endpoints matching `admin, staff, internal, manage, moderator, api/admin, /users/manage, debug, export, delete, approve` → `authz-candidates.txt`.
3. As a low-priv user: request each candidate directly (GET first). Record 200/403 vs the anonymous baseline (401/302). 403 on a real route = access control exists but check bypasses (case, trailing slash, `//`, `%2e`, header `X-Forwarded-For`-style tricks only if in scope).
4. Role tampering: modify `role`, `is_admin`, `permissions`, `tenant` in JSON bodies, cookies (read-only decode, don't forge signatures), and JWT claims (decode, note, only alg=none/none-signature tests if the policy allows active auth attacks) → replay.
5. Verb tampering: on endpoints the UI exposes as POST, try GET/PUT/PATCH/DELETE with another user's ID — missing function-level checks on non-GET verbs are classic.
6. Vertical check: staff-only functions reachable by customer account → record. Horizontal is `idor-hunt`'s job — here focus on *function* and *role* boundaries.
7. Rank **Leads** in report + JSON with severity hints (admin access = critical/high).

## Outputs

Under `outputs/vulns/<D>/`: `authz-candidates.txt`, `authz-leads.json` (`[{ "endpoint", "role_tested", "expected", "got", "bypass", "severity_hint" }]`), `broken-authz.md` (with Leads); append to `notes/`.

**Feeds**: confirmed leads → `04-reporting/triage-findings`. Details: `reference.md`; examples: `examples.md`.
