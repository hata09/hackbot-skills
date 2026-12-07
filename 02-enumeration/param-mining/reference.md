# param-mining — Tool reference

Install/usage for parameter mining tools. Load on demand.

## Prerequisites

- Python 3 + pip, Go `>= 1.22`, `jq`, `sed`/`awk`.
- Inputs from recon: `outputs/recon/<D>/archived-params.txt`, `js-params.txt`, `live-hosts.txt`.

## Tool table

| Tool | Role | Install | Key usage |
|---|---|---|---|
| ParamSpider | Mine params from Wayback/archive data | `pip install paramspider` or clone github.com/devanshbatham/ParamSpider | `paramspider -d target.com -o out/` |
| arjun | Hidden-param discovery via response comparison | `pip install arjun` (github.com/s0md3v/Arjun) | `arjun -i targets.txt -o hidden.json --stable -t 10` ; per-URL: `arjun -u <url> -m GET,POST` |
| x8 | Fast hidden-param scanner (response diff) | `cargo install x8` or release binary (github.com/Sh1Yo/x8) | `x8 -u "https://app.target.com/ep" -w params.txt -o out.txt` |
| qsreplace | Replace param values with FUZZ for fuzzing | `go install -v github.com/tomnomnom/qsreplace@latest` | `cat urls.txt \| qsreplace FUZZ > fuzz-targets.txt` |
| gf | Filter URL lists by param patterns | `go install -v github.com/tomnomnom/gf@latest` | `cat urls.txt \| gf xss` / custom patterns in `~/.gf/` |
| anew | Dedupe-append tool | `go install -v github.com/tomnomnom/anew@latest` | `cat new.txt \| anew all.txt` |

## Param wordlists

- SecLists `Discovery/Web-Content/burp-parameter-names.txt`, `raft-parameters.txt`.
- Build target-specific lists from `js-params.txt` (the app's own vocabulary beats generic lists).

## Practical notes

- **Dedupe param names**: `grep -oE '\?[^#]+' urls.txt | tr '&' '\n' | sed 's/^[?]*//; s/=.*//' | sort -u`.
- **Per-endpoint view**: `sed 's/=[^&]*/=/g'` strips values, keeping `path?param=&param2=` shapes.
- **High-value param names** to flag in Leads: `id, user, uid, file, path, url, redirect, return, next, token, key, debug, admin, role, email, password, export, download, callback, proxy`.
- Active fuzzing (arjun/x8) details: sub-skill `param-fuzzing`.

## Best-in-field reading

See `../RESOURCES.md`.
