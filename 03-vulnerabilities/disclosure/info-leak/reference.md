# info-leak — Reference: exposure classes, tools

Load on demand. OWASP A02:2025 (exposure side), CWE-200/209/538/532.

## Exposure classes

| Class | Where | Proof |
|---|---|---|
| Secrets in JS/bundles | js-secrets.txt, live JS | type + location, REDACTED value |
| Source maps | `<file>.js.map`, sourceMappingURL | map parses, contains original source |
| VCS dirs | /.git/, /.svn/, /.hg/ | HEAD 200 → git-dumper → grep history |
| Stack traces | triggered 500s | framework/version/paths visible |
| Internal data | headers (Via, Server details), bodies, errors | internal IPs/hostnames |
| Backup/config files | content-discovery sensitive-hits | file downloads |
| Public repo secrets | github/gitlab org repos | gitleaks/trufflehog scan (public repos only) |
| User enumeration | login/reset response diff | message/timing differs |

## Tools

| Tool | Role |
|---|---|
| gitleaks / trufflehog | secret scan (JS corpus, public repos, git history) |
| git-dumper | reconstruct /.git/ from exposed dir |
| curl + jq | source-map fetch/validate, header inspection |
| nuclei exposures templates | detect-only: `-t http/exposures/` |

## Rules

- Redact all secret values; type + location only.
- Validate leaked keys only via authorized channels; never use them.
- Public-repo scanning: clone public repos only, read-only.

## Best-in-field reading

See `../../RESOURCES.md` (disclosure section).
