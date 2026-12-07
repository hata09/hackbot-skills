# subdomain-bruteforce — Tool reference

Install/usage for the active brute-force stack. Load on demand.

## Prerequisites

- Go `>= 1.22` (`$(go env GOPATH)/bin` on PATH), `jq`.
- Wordlists under `~/wordlists/`: Jason Haddix `dns-Jhaddix.txt` (from his all.txt releases) and/or Daniel Miessler SecLists `DNS/` (github.com/danielmiessler/SecLists).
- Public resolver list `~/resolvers.txt`: `1.1.1.1`, `8.8.8.8`, `9.9.9.9`, `208.67.222.222` — never the target's authoritative NS.

## Tool table

| Tool | Role | Install | Key usage |
|---|---|---|---|
| shuffledns | Wildcard-aware mass brute force (massdns engine) | `go install -v github.com/projectdiscovery/shuffledns/cmd/shuffledns@latest` | `shuffledns -d target.com -w wordlist.txt -r resolvers.txt -threads 40 -o brute.txt` |
| puredns | Alternative brute/resolve engine | `go install github.com/d3mondev/puredns/v2/cmd/puredns@latest` | `puredns bruteforce wordlist.txt target.com -r resolvers.txt -w brute.txt` |
| massdns | High-performance resolver underneath | `git clone https://github.com/blechschmidt/massdns.git && cd massdns && make && sudo make install` | used by shuffledns/puredns |
| alterx | Permutation generation from found subs | `go install -v github.com/projectdiscovery/alterx/cmd/alterx@latest` | `cat subs.txt \| alterx -o perms.txt` |
| dnsgen | Permutation generation (python) | `pip install dnsgen` | `dnsgen subs.txt > perms.txt` |
| dnsx | Resolve/validate candidates, wildcard check | `go install -v github.com/projectdiscovery/dnsx/cmd/dnsx@latest` | `dnsx -l candidates.txt -resp-only -a -aaaa -cname -o resolved.txt` |
| ffuf | Virtual-host discovery on live IPs | `go install -v github.com/ffuf/ffuf/v2/cmd/ffuf@latest` | `ffuf -u http://<ip>/ -H "Host: FUZZ.target.com" -w wordlist.txt -mc all` |
| subzy / subjack | Dangling-CNAME takeover detection | `go install -v github.com/literally exploit...` — see github.com/lucciia/subzy or github.com/haccer/subjack | `subzy run --targets resolved.txt` |

## Practical notes

- **Wildcard filtering**: shuffledns handles wildcards automatically; with puredns, resolve 3 random labels first, record the IPs, then `grep -vFf wildcard-ips.txt brute.txt`.
- **Rate limits**: threads 25-50 max, `-timeout` generous; stay under the program's req/s limit and log the chosen rate in `notes/`.
- **Permutation pass**: after the base wordlist resolves, run alterx/dnsgen on the *found* subdomains — real names cluster (e.g. `api` → `api-dev`, `api2`).
- **Wordlist hygiene**: lowercase, strip trailing dots, dedupe: `tr '[:upper:]' '[:lower:]' < wl.txt | sed 's/\.$//' | sort -u`.
- All of this is ACTIVE recon — the parent skill must have confirmed the policy allows it before you run anything here.

## Best-in-field reading

See `../RESOURCES.md` for the curated list of top researchers and resources for this discipline (learn the methodology, not the hype).
