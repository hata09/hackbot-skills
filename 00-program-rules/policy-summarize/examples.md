# policy-summarize — Examples

## Example 1 — policy-checklist.md shape

```markdown
# Operational checklist — target-program (policy 2025-06-01)

## In scope
- target.com and *.target.com (multi-level OK; third-party-hosted subs excluded)
- Mobile apps: com.target.app (Android/iOS)

## Never do
- DoS/DDoS, social engineering, physical, malware, spam
- Automated scanning above 10 rps (50 rps hard cap overall); always send X-BugBounty header
- Test on out-of-scope hosts, even "just to look"

## Not rewarded
- Self-XSS, missing security headers, clickjacking without sensitive action, verbose error messages

## Bounty table
| Severity | Range | Examples |
|---|---|---|
| Critical | $5,000–$15,000 | RCE, SQLi with data access, auth bypass |
| High | $1,500–$4,000 | IDOR with PII, SSRF to metadata |
| Medium | $300–$1,000 | Reflected XSS, CSRF on sensitive action |
| Low | $100–$250 | Info disclosure |

## Disclosure
- 90-day coordinated disclosure; report via HackerOne; no public disclosure before fix + program approval.

## Open questions for operator
- Is staging.target.com in scope? (not listed)
```

## Example 2 — checklist.json skeleton

```json
{
  "in_scope": ["target.com", "*.target.com"],
  "forbidden": ["DoS", "social-engineering", "scanning>10rps"],
  "rate_limits": { "overall_rps": 50, "scanner_rps": 10, "header": "X-BugBounty" },
  "bounty_table": [
    { "severity": "critical", "range": "5000-15000 USD", "examples": ["RCE", "SQLi with data access"] },
    { "severity": "high", "range": "1500-4000 USD", "examples": ["IDOR with PII", "SSRF to metadata"] }
  ],
  "disclosure": { "timeline_days": 90, "coordinated": true },
  "open_questions": ["staging.target.com in scope?"]
}
```

Log the summarization run in `notes/session-<date>.md`.
