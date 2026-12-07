# session-resume — Reference: brief template, memory layout proposal

Load on demand.

## Session brief template (`session-brief-<date>.md`)

```markdown
# Session brief — <program> — <date>
## Scope in force (scope.json @ scope_date)
- IN: ...  OUT: ...  custom_headers: ...  rate_limits: ...
## Phases completed (outputs/)
- 01 recon: live-hosts N, archived-urls N, js-files N, tech hosts N
- 02 enumeration: api-endpoints N, params N, app-map done?, ports N
- 03 vulns: leads per class (idor N, sqli N, ...)
- 04: triaged-findings N (confirmed N)
## Open leads (top 10 by score, auth_required=none first)
| id | title | score | auth | next_skill |
## Dead ends / gotchas (from notes/)
- ...
## Next step (per FLOW.md)
- ...
```

## Proposed persistent memory (axis 1)

`outputs/memory/entities.jsonl` — one JSON object per line, append-only:

```json
{ "type": "host|endpoint|param|finding|decision", "id": "...", "data": {...}, "source_skill": "...", "session": "<date>", "ts": "ISO" }
```

Skills append entities they create; `session-resume` and triage query it. Files in
`outputs/` remain the source of truth; this is a queryable mirror.

## Best-in-field reading

See `../RESOURCES.md`.
