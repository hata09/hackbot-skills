---
name: policy-summarize
description: Digest the bug bounty policy into a one-page operational checklist — in-scope targets, forbidden techniques, rate limits, bounty/severity table, disclosure rules, safe-harbor conditions — kept in context all session. Use right after scope-guard, when the task mentions "policy", "rules", "checklist", "what is allowed", "bounty table" or "severity".
---

# policy-summarize

Policies are written for lawyers; the agent needs an operational checklist. One page, in plain terms: what you may test, what you must never do, how fast you may go, what each severity pays, and how/when to disclose. Ambiguities are not resolved by guessing — they are flagged to the operator before acting.

## Run

1. Consume the policy text (or `outputs/program/<slug>/scope.json` from `scope-guard`).
2. Produce the checklist: in-scope targets (with wildcard/exclusion notes), forbidden techniques, rate limits + testing rules, bounty table (severity → reward range → examples of qualifying bugs), out-of-scope bug classes (self-XSS, missing headers...), disclosure timeline + safe-harbor conditions, program contact.
3. Write `policy-checklist.md` + `checklist.json`; keep the checklist in context for the whole session.
4. List open questions for the operator (e.g. "is staging.target.com in or out?") in `notes/` — do not act on them until answered.

## Outputs

Under `outputs/program/<slug>/`: `policy-checklist.md` (the one-pager), `checklist.json` (`{ "in_scope": [...], "forbidden": [...], "rate_limits": {...}, "bounty_table": [{ "severity", "range", "examples" }], "disclosure": {...}, "safe_harbor": "...", "open_questions": [...] }`); append to `notes/`.

**Consumed by**: `04-reporting/*` (severity/CVSS mapping, disclosure rules) and all hunting skills (forbidden techniques). Details: `reference.md`; examples: `examples.md`.
