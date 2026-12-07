# subdomain-discovery — Tool reference

Prerequisites, installation and usage for every tool in the pipeline. Load on demand.

## Global prerequisites

- Linux/macOS shell, `curl`, `jq`, Go `>= 1.22` (`go install` puts binaries in `$(go env GOPATH)/bin`, add to `PATH`).
- Wordlists for brute force: e.g. Jason Haddix's `dns-Jhaddix.txt` (from his `all.txt` / `dns-Jhaddix.txt` releases) or `commonspeak2` subdomain lists. Store under `~/wordlists/`.
- subfinder provider config (`~/.config/subfinder/provider-config.yaml`) — see `passive-recon/reference.md`; without keys, anonymous sources still work.

## Tool table

| Tool | Phase | Install | Key usage |
|---|---|---|---|
| subfinder | passive | `go install -v github.com/projectdiscovery/subfinder/v2/cmd/subfinder@latest` | `subfinder -d target.com -silent -all -o subs.txt` |
| amass v4 | passive (+active if allowed) | `go install -v github.com/owasp-amass/amass/v4/...@master` | `amass enum -passive -d target.com -o amass.txt` ; brute: `amass enum -brute -w wordlist.txt -d target.com` (active — only if allowed) |
| assetfinder | passive | `go install github.com/tomnomnom/assetfinder@latest` | `assetfinder --subs-only target.com` |
| crt.sh | passive | none | `curl -s "https://crt.sh/?q=%25.target.com&output=json" \| jq -r '.[].name_value' \| sort -u` |
| dnsx | active (DNS) | `go install -v github.com/projectdiscovery/dnsx/cmd/dnsx@latest` | resolve: `dnsx -l subs.txt -resp-only -a -aaaa -cname`; wildcard check: `echo "random123.target.com" \| dnsx -resp-only -a` |
| shuffledns | active (brute) | `go install -v github.com/projectdiscovery/shuffledns/cmd/shuffledns@latest` | `shuffledns -d target.com -w wordlist.txt -r resolvers.txt -o brute-resolved.txt` (wildcard-aware, massdns-based) |
| puredns + massdns | active (brute, alt.) | `go install github.com/d3mondev/puredns/v2/cmd/puredns@latest`; massdns: `git clone https://github.com/blechschmidt/massdns.git && cd massdns && make` | `puredns bruteforce wordlist.txt target.com -r resolvers.txt -w brute-resolved.txt` |
| alterx / dnsgen | wordlist generation | `go install -v github.com/projectdiscovery/alterx/cmd/alterx@latest`; `pip install dnsgen` | `alterx -l subs.txt \| ...` or `dnsgen subs.txt` to generate permutations |
| httpx | active (HTTP probe) | `go install -v github.com/projectdiscovery/httpx/cmd/httpx@latest` | `httpx -l resolved.txt -status-code -title -web-server -tech-detect -follow-redirects -threads 50 -timeout 10 -json -o live-hosts.json` |

## Practical notes

- **Wildcard detection**: resolve 3-5 random labels; if all return the same IP(s), record them as `wildcard_ips` in `subdomains.json` and filter them from results (shuffledns does this automatically with `-wt`/wildcard handling; with puredns, filter manually with `jq`/grep on the IPs).
- **Resolvers list**: use public resolvers (1.1.1.1, 8.8.8.8, 9.9.9.9) in `resolvers.txt` for brute force to avoid hammering the target's authoritative NS.
- **Rate limits**: default to `-threads 25-50`, `-timeout 10`, and add `-retry 2` where available. If the program defines a req/s limit, stay below it and log the chosen rate in `notes/`.
- **amass v4 vs v3**: v4 install path is `github.com/owasp-amass/amass/v4/...@master`. Its active modes (`-brute`, `-active`) send traffic — use only when the policy allows.
- **httpx chaining**: httpx output feeds nuclei/katana later; keep both plain (`-o live-hosts.txt`) and `-json` (`-o live-hosts.json`) outputs.

## Merging pipeline (canonical)

```bash
cat subs.txt amass.txt assetfinder.txt ct.txt brute-resolved.txt 2>/dev/null \
  | tr '[:upper:]' '[:lower:]' | sed 's/\.$//' | sort -u > subdomains-all.txt

dnsx -l subdomains-all.txt -resp-only -a -aaaa -cname -o subdomains-resolved.txt

httpx -l subdomains-resolved.txt -status-code -title -tech-detect \
  -follow-redirects -threads 50 -timeout 10 \
  -o live-hosts.txt -json -o live-hosts.json
```

## Best-in-field reading

See `../RESOURCES.md` for the curated list of top researchers and resources for this discipline (learn the methodology, not the hype).
