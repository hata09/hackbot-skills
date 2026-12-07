# ssrf-hunt — Reference: targets, bypasses, metadata, tools

Load on demand. OWASP A10:2021 SSRF (2025: folded under A01/A05 exposure), CWE-918.

## High-value internal targets

- Cloud metadata: AWS `169.254.169.254/latest/meta-data/` (+ IMDSv2 PUT token flow), GCP `metadata.google.internal` (header `Metadata-Flavor: Google`), Azure `169.254.169.254/metadata/instance?api-version=2021-02-01`.
- Local services: `127.0.0.1:80/8080/8000/8888/9200/6379/11211/2375`, `[::1]`.
- Internal admin panels / actuator (`/actuator`, `/console`, `/manager/html`).

## Filter bypass cheat sheet

| Block | Bypass |
|---|---|
| `127.0.0.1` string | `127.1`, `2130706433`, `0x7f000001`, `0177.0.0.1`, `127.0.0.1.nip.io`, `localhost`, `0.0.0.0`, `[::1]` |
| `169.254.169.254` string | `2852039166`, `0xa9fea9fe`, `169.254.169.254.nip.io` |
| Scheme allowlist | `gopher://`, `file://`, `dict://`, redirect 302 to internal |
| URL parser vs filter mismatch | `http://trusted.com@127.0.0.1/`, backslash variants, `#@` tricks (Orange Tsai parser research) |
| DNS-level | rebinding via rbndr.us / 1u.ms (controlled TTL) |

## Tools

| Tool | Role |
|---|---|
| Burp Collaborator / interactsh / webhook.site | OOB confirmation + blind-SSRF exfil |
| ffuf | fuzz URL params with internal-target wordlists (low rate) |
| PayloadsAllTheThings SSRF | bypass wordlists |
| curl | manual confirmation of reflected responses |

## Severity hints

Blind SSRF (no reflection) = medium/low; internal service enumeration = high; cloud metadata credentials = critical. Always redact tokens in evidence.

## Best-in-field reading

See `../../RESOURCES.md` (ssrf section).
