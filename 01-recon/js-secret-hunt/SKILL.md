---
name: js-secret-hunt
description: Sub-skill of js-analysis — find secrets/API keys in JavaScript (SecretFinder, regex patterns, TruffleHog) and write them REDACTED. Invoke whenever js-analysis processes JS files. Never write raw secret values to outputs/ or notes/.
---

# js-secret-hunt (sub-skill of `js-analysis`)

**What**: detect hardcoded secrets in a JS corpus and emit a redacted findings list.

## Scope guard

In-scope hosts only. Hard rule: **redaction is mandatory** — record `type | file | line | REDACTED`, never the raw value, in `js-secrets.txt`, `notes/`, or the report.

## Run

1. Per downloaded JS file: `python3 SecretFinder.py -i <file> -o cli`.
2. Regex sweep with `rg`: `AKIA[0-9A-Z]{16}`, `ghp_[A-Za-z0-9]{36}`, `xox[bap]-...`, `eyJ...` JWTs, `-----BEGIN ... PRIVATE KEY-----`, `api[_-]?key\s*[:=]`.
3. Optional entropy pass: `trufflehog filesystem <scratch-dir> --no-verification --json`.
4. Redact every match (keep first 8 chars + `REDACTED` or fully mask) → append to `outputs/recon/<D>/js-secrets.txt`.
5. Report only counts + types in `js-analysis.md` / `js-analysis.json`; log the run in `notes/`.

Install: `js-analysis/reference.md` (SecretFinder, TruffleHog, rg patterns).
