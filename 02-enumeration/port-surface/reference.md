# port-surface — Tool reference

Install/usage for port/service scanning. Load on demand.

## Prerequisites

- Go `>= 1.22`; nmap (`apt install nmap`). Root/CAP_NET_RAW usually needed for naabu SYN scans (or use `-scan-type connect` as fallback).
- Input: in-scope IPv4 from `outputs/recon/<D>/subdomains-resolved.txt`.

## Tool table

| Tool | Role | Install | Key usage |
|---|---|---|---|
| naabu | Fast port scanner (ProjectDiscovery) | `go install -v github.com/projectdiscovery/naabu/v2/cmd/naabu@latest` | top ports: `naabu -iL ips.txt -top-ports 100 -rate 1000 -verify -silent -o open-ports.txt`; full: `-p -` (only if policy allows) |
| nmap | Service/version detection on found ports ONLY | `apt install nmap` | `nmap -sV -sC -p 80,8080,9000 --open -iL hosts.txt -oA services` |
| masscan | Very fast full-range (use only if explicitly allowed) | `apt install masscan` | `masscan -p1-65535 -iL ips.txt --rate=1000` — loud; policy first |
| httpx | Confirm web services on found ports | see 01-recon | `naabu ... -o ports.txt` then build `http://host:port` list and probe with httpx |

## Practical notes

- **Policy first**: many programs forbid or cap port scanning. If forbidden, skip naabu/masscan entirely and rely on DNS/HTTP recon; record the verdict in `notes/`.
- **Never scan**: RFC1918/link-local ranges as *targets* (cloud metadata 169.254.169.254 is reached via SSRF from the app, not scanned), third-party IPs.
- **Web-relevant ports**: 80, 443, 8080, 8443, 8000-8099, 9000-9100 (admin panels), 3000/5000 (dev servers), 6379 (Redis), 27017 (Mongo), 3306/5432 (DBs), 11211 (Memcached), 2375/2376 (Docker), 9200 (Elasticsearch).
- **False positives**: always `-verify` with naabu; confirm with nmap `--open`.
- **Rate**: cap `-rate` per policy (e.g. 1000-1500 pps for naabu top-ports), log it.

## Best-in-field reading

See `../RESOURCES.md`.
