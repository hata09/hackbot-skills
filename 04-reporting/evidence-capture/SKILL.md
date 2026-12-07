---
name: evidence-capture
description: Sub-skill of report-write — capture PoC evidence in a consistent, triager-friendly format: numbered request/response Markdown files (curl + headers + body) and screenshots per finding folder, under outputs/report/<program>/<id>/evidence/. Invoke for every confirmed finding before writing report.md.
---

# evidence-capture (sub-skill of `report-write`)

**What**: one folder per finding, numbered evidence files in order of the attack chain. Requests/responses are Markdown files containing the ready-to-run curl, the raw request, and the raw response; screenshots are PNG files referenced from the MD. Output: `outputs/report/<program-slug>/<id>/evidence/`.

## Scope guard

Evidence only for confirmed, in-scope findings. Redact before saving: other users' data, tokens, cookies, secrets — replace with `REDACTED`. Minimum data to prove the bug, nothing more.

## Run

1. `mkdir -p outputs/report/<program-slug>/<id>/evidence/`.
2. For each step of the PoC, in order, write `NN-request.md` (curl command + request headers + body) and `NN-response.md` (status line + relevant headers + body excerpt) — format in `reference.md`.
3. Screenshots: `NN-<what-it-shows>.png` (browser screenshot of the page/action or the tool showing impact); reference each from the nearest request/response MD and from `report.md`.
4. Cross-link: every evidence file header names the finding id and step; `flow.md` (written by `report-write`) references these files.
5. Log captured evidence in `notes/`; hand the folder back to `report-write`.

Format spec + capture commands (curl, Burp export, gowitness/chromium headless): `report-write/reference.md`.
