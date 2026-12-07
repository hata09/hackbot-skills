# policy-summarize — Reference: policy sections to extract

Load on demand.

## Canonical policy sections (all platforms)

| Section | What to extract |
|---|---|
| Scope / Targets | in-scope assets table (domain, wildcard, URL, IP range, mobile app, source code), eligibility per asset |
| Out of scope | explicit exclusions + bug classes not rewarded (self-XSS, missing headers, clickjacking w/o impact, rate-limit bypass w/o impact...) |
| Rules of engagement | forbidden techniques (DoS/DDoS, social engineering, physical, malware, spam), automated scanning restrictions, identifying headers |
| Rate limits | req/s caps, burst rules, "stop if you degrade service" |
| Testing accounts | self-registration rules, provided credentials, 2FA handling |
| Safe harbor | good-faith conditions, what voids it (data exfiltration beyond PoC, privacy violations) |
| Rewards / bounty table | severity → payout range, what qualifies per severity, duplicates, bonus programs |
| Disclosure | timeline (e.g. 90 days), coordinated disclosure, public disclosure rules, report quality requirements |
| Contact / escalation | program contact, mediation, response SLAs |

## Checklist output rules

- One page max in `policy-checklist.md`; tables over prose.
- Every "forbidden" and "out-of-scope" item must be phrased as an action rule ("never...", "do not...").
- Bounty table: keep severity + range + examples; this drives CVSS mapping in `04-reporting`.
- Anything ambiguous → `open_questions` in checklist.json + `notes/`, never silently resolved.

## Best-in-field reading

See `../RESOURCES.md`.
