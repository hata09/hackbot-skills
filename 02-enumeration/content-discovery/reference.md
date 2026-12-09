# content-discovery — Tool reference

Install/usage for content discovery tools. Load on demand.

## Prerequisites

- Go `>= 1.22`, Python 3, `curl`, `jq`; wordlists under `~/wordlists/` or `/usr/share/seclists/Discovery/Web-Content/` (apt: `seclists`).

## Tool table

| Tool | Role | Install | Key usage |
|---|---|---|---|
| ffuf | Fast fuzzer (paths, extensions, params) | `go install -v github.com/ffuf/ffuf/v2/cmd/ffuf@latest` | `ffuf -u https://app.target.com/FUZZ -w common.txt -mc 200,301,302,401,403 -ac -rate 50 -t 20 -o discovered.txt` |
| feroxbuster | Recursive content discovery | `go install -v github.com/epi052/feroxbuster@latest` (or cargo) | `feroxbuster -u https://app.target.com -w raft-medium-directories.txt --depth 3 -r -o ferox.txt` |
| gobuster | Simple dir/file brute | `apt install gobuster` | `gobuster dir -u https://app.target.com -w common.txt -t 20 --no-error` |
| dirsearch | Python alternative | `pip install dirsearch` | `dirsearch -u https://app.target.com -w common.txt --max-rate 50` |
| httpx | Probe/triage discovered URLs | see 01-recon | `httpx -l discovered.txt -status-code -title -content-length -mc 200,401,403 -json -o triaged.json` |
| gf | Pattern filter over URL lists | `go install -v github.com/tomnomnom/gf@latest` + clone github.com/tomnomnom/gf | `cat urls.txt \| gf interesting-404s` |

## Wordlists

- SecLists `Discovery/Web-Content/`: `common.txt`, `raft-small/medium/large-{directories,files}.txt`, `big.txt`; extensions list for `-x`.
- **AssetNote commonspeak2** content wordlists (github.com/assetnote/commonspeak2-wordlists) — data-driven from BigQuery, refreshed; run a second ffuf pass with it when SecLists plateaus.
- Sensitive-file seed list (check on every host): `/.git/HEAD`, `/.env`, `/config.php.bak`, `/backup.zip`, `/server-status`, `/phpinfo.php`, `/.DS_Store`, `/.svn/entries`, `/web.config`, `/crossdomain.xml`.
- Archive seeds: `outputs/recon/<D>/archived-urls-filtered.txt`.

## Practical notes

- **Rate limits**: fuzzing is loud — set `-rate`/`-t`/`--max-rate` within the program limit (e.g. 50 req/s, 20 threads), log the chosen rate in `notes/`.
- **Auto-calibration**: ffuf `-ac` filters wildcard/soft-404 noise; feroxbuster does it natively.
- **403 = exists**: keep 401/403 in `-mc` and triage them separately.
- **Extensions**: second pass with `-x .php,.asp,.aspx,.jsp,.json,.xml,.bak,.old,.zip,.sql,.env,.yml`.
- **FUZZ placement**: path (`/FUZZ`), extension (`/FUZZ.txt`), dotfile (`/.FUZZ`), param (`?FUZZ=1`).

## Best-in-field reading

See `../RESOURCES.md` (learn the methodology, not the hype).
