---
name: stored-xss
description: Find stored/persistent XSS on in-scope apps — inject into persistence points (profiles, comments, reviews, tickets, uploads metadata, import/export, admin panels) and trigger execution in another user's or admin's context. Use when the task mentions "stored XSS", "persistent XSS", "second-order XSS", "XSS in admin panel".
---

# stored-xss

Stored XSS is reflected XSS with a database in between: the payload persists and fires in *another* session's context — the highest-value XSS because admin panels, support tools, and exported documents (PDF rendered in browser) execute it with privileged sessions. The hunt: map every input that gets saved and re-rendered (profile fields, comments, reviews, filenames, CSV/XML import preview, chat, webhook URLs rendered back), inject a marker payload, then view the rendering surface as a different account (or note the admin surface) and confirm execution. Watch sanitization differences between input and output contexts, and stored→DOM flows (saved value fed into innerHTML).

## Scope guard

Load `scope.json` via `scope-guard`; in-scope hosts only, rate limits apply. Use your own test accounts; if you prove execution in an admin context, use a harmless marker (`alert(document.domain)` / collaborator callback) — never fire at real users. Self-XSS is usually not rewarded unless it fires in another user's session (check `checklist.json`).

## Run

1. Inputs: `app-map.json` (features/flows), `api-endpoints.txt`, `crawl-forms.txt` (all input fields), upload endpoints.
2. Persistence points list: profile/bio/name, comments/reviews, support tickets, chat messages, filenames/metadata, import preview (CSV/XML/JSON), export templates, webhook/callback URLs displayed in UI, notification emails rendered as HTML.
3. Inject a unique marker payload per point (e.g. `"><img src=x onerror=...>` adapted to context); record where it's stored.
4. Trigger rendering: reload the page as another test account; check admin/support surfaces if in scope; check email/export renderers.
5. Confirm execution in a real browser (screenshot) or via collaborator callback; note the executing context (admin session = critical).
6. Rank **Leads** (sink page, field, payload, executing context, proof) in report + JSON.

## Outputs

Under `outputs/vulns/<D>/`: `stored-xss-points.txt`, `stored-xss-leads.json` (`[{ "field", "store_endpoint", "render_page", "context", "payload", "proof", "severity_hint" }]`), `stored-xss.md` (with Leads); append to `notes/`.

**Feeds**: confirmed leads → `04-reporting/triage-findings`. Details: `reference.md`; examples: `examples.md`.
