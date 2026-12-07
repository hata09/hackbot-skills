# passive-recon — Tool reference

Deep dive on prerequisites, installation and usage of every tool this skill relies on. Load this file only when you need exact commands.

## Global prerequisites

- A Linux/macOS shell with `curl`, `jq`, `whois`, `git`, and Go (`>= 1.22`) for `go install` builds. Go binaries land in `$(go env GOPATH)/bin` — add it to `PATH`.
- Optional API keys stored in the session environment or a `~/.config` provider file (never hardcode keys in notes/outputs):
  - subfinder sources (see provider config below), Shodan (`SHODAN_API_KEY`), Censys (`CENSYS_API_ID`/`CENSYS_API_SECRET`), GitHub token (`GITHUB_TOKEN`) for higher rate limits.

## Tool table

| Tool | Purpose in this skill | Install | Key usage |
|---|---|---|---|
| subfinder | Passive subdomain enumeration from ~40 sources | `go install -v github.com/projectdiscovery/subfinder/v2/cmd/subfinder@latest` | `subfinder -d target.com -silent -o ct-passive-subs.txt` |
| amass (v4) | Passive intel on the org/domain | `go install -v github.com/owasp-amass/amass/v4/...@master` | `amass intel -passive -d target.com -o amass-intel.txt` |
| crt.sh | Certificate transparency log mining | none (web API) | `curl -s "https://crt.sh/?q=%25.target.com&output=json" \| jq -r '.[].name_value' \| tr ',' '\n' \| sort -u` |
| whois | Registrar / contacts / nameservers | `apt install whois` | `whois target.com` |
| dnsx | Resolve public records via public resolvers (no probing of target infra beyond DNS) | `go install -v github.com/projectdiscovery/dnsx/cmd/dnsx@latest` | `echo target.com \| dnsx -a -aaaa -ns -mx -txt -resp-only` |
| search engines | Google dorks, GitHub, LinkedIn | browser or `curl` where allowed | dorks: `site:target.com`, `"@target.com"`, `filetype:pdf target.com`, `inurl:admin` |
| Shodan / Censys (optional) | Read-only infra lookup if keys present | CLI or API | `shodan search "hostname:target.com"` / Censys hosts search |

## subfinder provider configuration (important)

subfinder works out of the box with anonymous sources (crt.sh, hackertarget, etc.), but many high-value sources (SecurityTrails, Censys, GitHub, Shodan, VirusTotal, ZoomEye, FullHunt, etc.) require API keys. Create `~/.config/subfinder/provider-config.yaml`:

```yaml
# example — fill only the keys you own
censys: ["<id>:<secret>"]
shodan: ["<key>"]
github: ["ghp_..."]
securitytrails: ["<key>"]
virustotal: ["<key>"]
zoomeye: ["<user>:<pass>"]
```

List configured vs missing sources with `subfinder -ls` / check the docs at docs.projectdiscovery.io. Never log keys into `notes/` or `outputs/`.

## amass notes (v4)

- v4 install path is `github.com/owasp-amass/amass/v4/...@master` (the old v3 path is deprecated).
- `amass intel -passive -d target.com` performs OSINT-based intel (org name, ASNs, related domains) without touching the target.
- Config/graph DB live under `~/.config/amass/`; use `-config` to point elsewhere if needed.

## crt.sh practical tips

- Rate limits are aggressive; add `sleep` between queries and cache results in `outputs/recon/<D>/ct-subdomains.txt`.
- `%.target.com` matches one label level; repeat with `%.%.target.com` style queries or use subfinder's crtsh source instead of hammering crt.sh.

## Passive-only discipline

- Allowed: crt.sh, whois servers, public DNS resolvers, search engines, public APIs, GitHub.
- Forbidden in this skill: any HTTP/TCP/ICMP packet to IPs or hostnames belonging to the target. DNS resolution of the target's own names is borderline — prefer public resolvers and treat results as data, never probe the resolved hosts here.

## Best-in-field reading

See `../RESOURCES.md` for the curated list of top researchers and resources for this discipline (learn the methodology, not the hype).
