# scope-guard — Examples

## Example 1 — Load a HackerOne policy and emit scope.json

```bash
mkdir -p outputs/program/target-program notes
# fetch policy page (or use the operator-provided file)
curl -sL "https://hackerone.com/target-program/policy" -o /tmp/policy.html
# extract scope table + rules manually or with jq on embedded JSON; then write:
cat > outputs/program/target-program/scope.json <<'EOF'
{
  "program": "target-program",
  "policy_url": "https://hackerone.com/target-program/policy",
  "scope_date": "2025-06-01",
  "in_scope": [
    { "asset": "target.com", "type": "domain" },
    { "asset": "*.target.com", "type": "wildcard", "note": "multi-level included; third-party-hosted subs excluded" }
  ],
  "out_of_scope": ["status.target.com (third-party status page)"],
  "exclusions": ["any subdomain resolving to third-party SaaS/CDN"],
  "rate_limits": { "global_rps": 50, "scanner_rps": 10, "per_host_rps": 5, "burst": 20, "note": "back off on 429/503" },
  "custom_headers": {
    "User-Agent": "BountyHunter Research (contact: you@example.com)",
    "X-BugBounty": "yourhandle"
  },
  "forbidden_techniques": ["DoS", "social engineering", "physical access", "scanner-only reports without PoC"],
  "testing_rules": { "accounts": "self-registered only" },
  "safe_harbor": "good-faith testing within policy; stop on request",
  "loaded_at": "2025-06-10T09:00:00Z"
}
EOF
```

## Example 2 — Enforce on a target (the per-action check)

```bash
# pseudo-check every skill performs before touching a host:
HOST=api.target.com
jq -e --arg h "$HOST" '
  (.in_scope[] | select(.asset == $h or ($h | endswith("." + (.asset | sub("^\\*\\."; "")))))
  and (.out_of_scope | map(. as $o | $h | startswith($o)) | any | not)
' outputs/program/target-program/scope.json >/dev/null \
  && echo "IN SCOPE: $HOST" >> notes/session-$(date +%F).md \
  || echo "REFUSED (out of scope): $HOST"
```

## Example 3 — scope.md summary shape

```markdown
# Scope — target-program (policy dated 2025-06-01)
- IN: target.com, *.target.com (multi-level; third-party-hosted subs excluded)
- OUT: status.target.com; anything not listed; third-party SaaS/CDN subdomains
- Limits: 50 req/s overall, 10 rps for automated scanning, X-BugBounty header required
- Forbidden: DoS, social engineering, physical, scanner-only reports
```
