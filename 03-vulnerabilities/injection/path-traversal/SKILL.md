---
name: path-traversal
description: Find path traversal / LFI on in-scope endpoints that take file parameters — bypass extension and directory filters with encodings (double URL, unicode, overlong UTF-8), dot-segments, null bytes (legacy), absolute paths, and wrappers (php://filter, file://, zip://, phar://); escalate read-only first (source code, /etc/passwd, env), LFI→RCE only via log/phar/filter-chain if policy allows. Use when the task mentions "path traversal", "LFI", "file read", "directory traversal", "php://filter".
---

# path-traversal

Any parameter that names a file (`file`, `path`, `page`, `template`, `lang`, `doc`, `download`, `img`) is a candidate. The bug is a filter that can be decoded around: `../` after URL-decoding, double-encoded `%252e%252e%252f`, unicode/overlong UTF-8, mixed separators, absolute paths, or an extension check defeated by a null byte or a wrapper (`php://filter/convert.base64-encode/resource=index.php` reads source). Methodology: baseline (existing file loads), then traversal to a known file (`/etc/passwd`, `win.ini`), then bypass variants per filter observed; escalate to source/config/env reads (read-only proof), LFI→RCE (log poisoning, phar deserialization, filter chains) only if the policy allows and with benign payloads.

## Scope guard

Load `scope.json` via `scope-guard`; in-scope hosts only, rate limits apply. Read-only proof first (file contents, not execution); no RCE chains on production unless the policy explicitly allows; no data exfiltration beyond proof (redact).

## Run

1. Inputs: `params-all.txt`, `api-endpoints.txt` — grep file-ish params; `content-discovery` download endpoints.
2. Baseline: `?file=index.html` → 200; then `?file=../../../etc/passwd` (adjust depth by finding it: count until 200).
3. Filter detection: does it 400 on `../`? on `.php`? on `/`? Note the filter type (blacklist/whitelist/extension/regex).
4. Bypass per filter: double-URL-encode, unicode `%c0%af`, overlong UTF-8, `....//` (filter strips `../` once), `..;/`, null byte `%00` + valid extension (legacy PHP/Perl), absolute path, `php://filter/...`, `file://`, `zip://`/`phar://` wrappers if PHP.
5. Targets (read-only): `/etc/passwd`, `C:\windows\win.ini`, app source (`index.php` via filter base64), `.env`, config files, `proc/self/environ`.
6. Rank **Leads** (endpoint, param, filter, bypass, file read, severity_hint) in report + JSON.

## Outputs

Under `outputs/vulns/<D>/`: `traversal-candidates.txt`, `path-traversal-leads.json` (`[{ "endpoint", "param", "filter", "bypass", "proof", "severity_hint" }]`), `path-traversal.md` (with Leads); append to `notes/`.

**Feeds**: confirmed leads → `04-reporting/triage-findings`. Details: `reference.md`; examples: `examples.md`.
