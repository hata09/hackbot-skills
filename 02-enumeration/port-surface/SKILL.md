---
name: port-surface
description: Map open ports and services on in-scope hosts — fast scan with naabu (top ports, then full if allowed), confirm with nmap -sV -sC on found ports only, and note web-relevant services (8080/8443/9xxx admin panels) and cloud-metadata exposure. Use when the task mentions "port scan", "naabu", "nmap", "services", "open ports", "non-HTTP services".
---

# port-surface

Most bug bounty bugs are on 80/443, but the forgotten services on other ports are often the softest targets: admin panels on 8080/8081/9000, databases exposed on 3306/5432/27017, cloud metadata on 169.254.169.254. Port scanning is the loudest active technique — many programs restrict or forbid it, so check the policy first; when allowed, scan fast and shallow (naabu top-100/full at a capped rate, `-verify` to kill false positives) and only run nmap service detection on ports that actually answered. Never scan private/RFC1918 ranges or third-party IPs that merely resolve from target DNS.

## Scope guard

Load `scope-guard` first; scan only IPs/hosts explicitly in scope (from `outputs/recon/<D>/subdomains-resolved.txt` IPs, filtered to the program's scope). If the policy forbids port scanning or caps rates, record that and stop. Never scan link-local/metadata IPs *from* the target network as a target itself — metadata endpoints are probed from the app (SSRF), not scanned.

## Run

1. Log scope + policy verdict on scanning in `notes/`; extract in-scope IPv4 from resolved subdomains.
2. Fast scan: `naabu -iL ips.txt -top-ports 100 -rate <policy-cap> -verify -silent -o open-ports.txt`; full `-p -` only if allowed.
3. Service detection on found ports only: `nmap -sV -sC -p <ports> <hosts> -oA services` → `services.txt`.
4. Classify: web (80/443/8080/8443...), admin panels (Tomcat/Jenkins/Grafana/Redis...), DBs, SSH/RDP, metadata-adjacent.
5. Cross-reference with `tech-fingerprint.json` (default panels on odd ports); rank **Leads** (exposed DB, admin panel on non-standard port, outdated service version).

## Outputs

Under `outputs/enumeration/<D>/`: `ips-inscope.txt`, `open-ports.txt`, `services.txt`, `port-surface.md` (with Leads), `port-surface.json`; append to `notes/`.

**Feeds**: `config/misconfig-hunt`, `authentication/broken-auth` (exposed admin/DB), SSRF planning. Tool install/usage: `reference.md`; concrete runs: `examples.md`.
