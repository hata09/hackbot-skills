# js-secret-hunt — Tool reference

Install/usage for secret detection in JS. Load on demand.

## Prerequisites

- Python 3 + pip, `ripgrep` (`rg`), optional Go for gitleaks.
- A scratch dir with downloaded JS bodies (produced by `js-analysis`), outside the repo.

## Tool table

| Tool | Role | Install | Key usage |
|---|---|---|---|
| SecretFinder | Regex-based secret patterns in JS (API keys, tokens, JWTs, auth headers) | `git clone https://github.com/m4ll0k/SecretFinder.git && pip3 install -r SecretFinder/requirements.txt` | `python3 SecretFinder.py -i app.js -o cli` (or `-i https://host/app.js`) |
| TruffleHog | Entropy + verified credential detection on a whole corpus | `pip install trufflehog` or release binary | `trufflehog filesystem /tmp/js-target --no-verification --json` |
| gitleaks | Alternative secret scanner (also scans git history) | `go install -v github.com/gitleaks/gitleaks/v8@latest` | `gitleaks detect --source /tmp/js-target --no-git --redact` |
| rg patterns | Fast manual sweep | `apt install ripgrep` | see patterns below |

## Regex patterns (always redact before saving)

```bash
rg -oE 'AKIA[0-9A-Z]{16}'                       # AWS access key
rg -oE 'ghp_[A-Za-z0-9]{36}|github_pat_[A-Za-z0-9_]{22,}'   # GitHub tokens
rg -oE 'xox[bap]-[A-Za-z0-9-]+'                 # Slack
rg -oE 'eyJ[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}'  # JWT
rg -oE '-----BEGIN [A-Z ]*PRIVATE KEY-----'     # PEM blocks
rg -oiE '(api[_-]?key|secret|password|token)["'\'']?\s*[:=]\s*["'\''][^"'\'']{8,}'  # assignments
```

## Redaction pipeline (mandatory)

Every match must be stored as `type | file | line | REDACTED`. Example redactor:

```bash
sed -E 's/((AKIA|ghp_|xox|eyJ|api[_-]?key|secret|password|token).{0,6}).*/\1REDACTED/I'
```

Apply it to SecretFinder/rg/trufflehog output BEFORE writing to `js-secrets.txt`, `notes/`, or any report. Never paste a raw token anywhere — not even in chat.

## Practical notes

- Minified bundles: run SecretFinder on the raw file; run rg with `-o` for matches only.
- High-entropy strings from TruffleHog need manual confirmation — record only confirmed types.
- If a secret looks live, note `type | host | file` so phase 03/04 can validate it through an authorized channel — do not test it yourself here.

## Best-in-field reading

See `../RESOURCES.md` for the curated list of top researchers and resources for this discipline (learn the methodology, not the hype).
