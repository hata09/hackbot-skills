# recon-loop — Reference: advanced sources, fixpoint criteria

Load on demand.

## Advanced reliable sources (API keys where noted)

| Source | What it adds | Install/access |
|---|---|---|
| ProjectDiscovery Chaos | curated subdomain dataset | `chaos -d D` (PDCP key) |
| crt.sh multi-level | `%.%.D` deep SANs | curl |
| GitHub code search | org repos: hostnames, keys, internal URLs | `gh search code` / API |
| VirusTotal / SecurityTrails / Censys | passive DNS, subdomains, certs | API keys |
| AlienVault OTX | passive DNS + URLs | `otx` API |
| URLScan | scanned hosts, tech | urlscan.io API |
| asnmap | ASN→CIDR of resolved IPs (attack-surface expansion) | `go install …/asnmap/cmd/asnmap@latest` |
| alterx / dnsgen | permutations of found subs | 02 tools |
| WHOIS / acquisitions | registrant ns/hostnames → sister domains; recent acquisitions often in scope via wildcard and forgotten | `whois`, SecurityTrails |

## Fixpoint criteria

Stop when a full iteration adds **zero** new in-scope hosts, endpoints, params, or files. Cap iterations (e.g. 5) to avoid infinite loops; log the cap hit in `notes/`.

## Best-in-field reading

See `../RESOURCES.md`.
