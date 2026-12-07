# param-fuzzing — Tool reference

Install/usage for hidden-parameter discovery. Load on demand.

## Prerequisites

- Python 3 + pip, Rust/cargo (for x8), wordlists in `~/wordlists/`.

## Tool table

| Tool | Role | Install | Key usage |
|---|---|---|---|
| arjun | Hidden params via response analysis (s0md3v) | `pip install arjun` | `arjun -i targets.txt -o hidden.json --stable -t 10 -d 5`; per-URL: `arjun -u https://app.target.com/search -m GET,POST -o out.json` |
| x8 | Fast response-diff param scanner | `cargo install x8` (github.com/Sh1Yo/x8) | `x8 -u "https://app.target.com/ep" -w ~/wordlists/burp-parameter-names.txt --max-redirects 0 -o out.txt` |
| ParamSpider | Passive param mining from archives | `pip install paramspider` | `paramspider -d target.com -o out/ --exclude subs` |

## Wordlists

- SecLists `Discovery/Web-Content/burp-parameter-names.txt` (base), `raft-parameters.txt` (big).
- Target-specific: merge `js-params.txt` — the app's own params first.

## Practical notes

- **Be surgical**: fuzz 10-50 chosen endpoints (auth, search, profile, file download, admin), not the whole host. Log endpoints + rate in `notes/`.
- **arjun flags**: `--stable` (fewer false positives), `-t` threads, `-d` delay, `-m GET,POST` methods.
- **Confirm**: arjun/x8 hits get a manual `curl` with and without the param, comparing status/content-length before being written as confirmed in `params-hidden.txt`.
- Rate limits are the binding constraint — if the program allows only a few req/s, prefer x8 (fast) on a small target list.

## Best-in-field reading

See `../RESOURCES.md`.
