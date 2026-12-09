# FP review prompt — hunt false positives in the findings

Paste after `triage-findings` has produced `triaged-findings.json`. Goal: kill false
positives and weak claims BEFORE `report-write`, so only real, reproducible,
in-scope findings get reported.

---

Review every entry in `outputs/report/<program>/triaged-findings.json` (and the raw
`outputs/vulns/<D>/*-leads.json`) for false positives. For each finding, check:

1. **Reproducibility**: re-run the PoC steps exactly as written, from a clean session.
   Not reproducible 2/3 times → mark `flaky` or drop with reason.
2. **Root-cause dedupe**: group by (endpoint, param, bug class); keep the strongest
   evidence per root cause, merge the rest as duplicates with the kept id.
3. **Scope**: host must match `scope.json` (exclusions win over wildcards); bug class
   must not be in `checklist.json` "not rewarded" (self-XSS, missing headers without
   impact, scanner-only output, verbose errors alone...).
4. **Real impact, not theoretical**: does the response actually contain foreign data /
   execution proof / state change? A WAF block page, a generic 500, or a client-side-only
   effect = FP unless proven otherwise. Verify severity vs the bounty table — downgrade
   overestimates (credibility with triagers).
5. **Environmental artifacts**: lab/test data, cached responses, third-party services,
   rate-limit pages misread as authz, WAF interstitials misread as 403-bypass.
6. **Evidence quality**: evidence files exist and match the claim (request MD shows the
   payload, response MD shows the effect, screenshot shows execution); redacted properly.
7. **Policy-forbidden vectors**: anything achieved via DoS, social engineering, or a
   forbidden technique → drop with reason `forbidden-technique`.

Output: an updated `triaged-findings.json` where each entry has
`status: confirmed|dropped`, `drop_reason`, `dedup_of`, `severity`, `cvss`, plus a
short `fp-review.md` listing what was dropped and why (grouped by reason). Append the
review to `notes/session-<date>.md`. Only `confirmed` entries go to `report-write`.
