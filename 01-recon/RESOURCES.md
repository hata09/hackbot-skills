# RESOURCES — Best-in-field reading for recon

Curated resources from the researchers and hackers who defined modern web bug bounty recon.
Use this to learn the **methodology**, not to chase every new tool.

> Anti-FOMO rule: methodology from top practitioners ages slowly; tools churn fast.
> Master the *why* (attack-surface thinking, what to look for, how to triage) from the
> people below, then pick the tools that fit the program's scope and rate limits.
> A new tool released last week is not a reason to redo your recon.

## General methodology

- **Jason Haddix — The Bug Hunter's Methodology (TBHM), v4 "Recon Edition"** (NahamCon 2020 talk + continuously updated notes, jhaddix.com / GitHub mirrors). The reference recon methodology: **attack-surface thinking** — expand via ASN ranges, WHOIS registrant/ns/hostnames, and **acquisition recon** (subsidiaries and recently acquired domains are often forgotten and in scope via wildcard). This repo's README is built on his DEF CON 34 "Recon Hackbots Using Agent Frameworks".
- **AssetNote Commonspeak2** (github.com/assetnote/commonspeak2-wordlists) — wordlists generated from BigQuery datasets (content discovery + subdomains), refreshed as the web changes. Better than static lists for content discovery; use alongside SecLists.
- **NahamSec — Resources for Beginner Bug Bounty Hunters** (github.com/nahamsec/Resources-for-Beginner-Bug-Bounty-Hunters), incl. talk list ("It's the Little Things", BSides Portland 2018).
- **TomNomNom — "Who, What, Where, When, Wordlist"** (NahamCon 2020): the mindset of treating recon as data + wordlists.
- **PortSwigger Web Security Academy** (portswigger.net/web-security) — the best structured foundation for what recon feeds into.
- **HackerOne Hacktivity / Bugcrowd Forum writeups** — real paid bugs, read the recon section of each.

## passive-recon

- Certificate Transparency: crt.sh, certificate-transparency.org — what CT logs leak and why `%.domain` matters.
- BGP/ASN: bgp.he.net, Team Cymru IP→ASN — reading announced ranges read-only.
- Shodan/Censys documentation (with API keys) — banner/host search syntax.

## subdomain-discovery

- **Jason Haddix's wordlists**: `all.txt` / `dns-Jhaddix.txt` — the standard brute-force base.
- **AssetNote commonspeak2** subdomain wordlists — data-driven, current.
- **Daniel Miessler — SecLists** (github.com/danielmiessler/SecLists), DNS Discovery section.
- **Permutation generation**: alterx (projectdiscovery) / dnsgen — mutate found subs (`api`→`api2`, `dev-api`, …); feeds `subdomain-bruteforce`.
- OWASP Amass user guide (github.com/owasp-amass/amass) — passive vs active modes, graph DB.
- ProjectDiscovery docs (docs.projectdiscovery.io): subfinder provider config, dnsx, shuffledns, httpx flags.
- 0xffsec Handbook — "Subdomain Enumeration: The Ultimate Guide" (passive → brute → permutation → resolve → vhost → takeover pipeline).
- Subdomain takeover: subzy / subjack docs — dangling CNAME detection (a classic high-severity class).

## historical-recon

- Wayback Machine CDX API docs (web.archive.org/cdx) — what the archive actually stores.
- Common Crawl index API docs (index.commoncrawl.org) — matchType=domain, pagination, polite crawling.
- waymore (github.com/khast3x/waymore) — archived response *bodies*: developer comments, extra params, old links.
- gau / waybackurls / urlfinder READMEs — which sources each one queries (urlfinder also covers AlienVault OTX, Common Crawl, VirusTotal).

## js-analysis

- **LinkFinder** (github.com/GerbenJavado/LinkFinder) and **xnLinkFinder** (github.com/xnl-h4ck3r/xnLinkFinder) — endpoint/param extraction regexes.
- **SecretFinder** (github.com/m4ll0k/SecretFinder) — secret patterns in JS.
- Source maps: search "source map exposure bug bounty" — `.js.map` files exposing original source, comments, internal hostnames.
- PortSwigger Web Security Academy — DOM XSS labs: tracing source→sink flow.

## tech-fingerprint

- WhatWeb (github.com/urbanadventurer/WhatWeb) and Wappalyzer — what signatures detect, and their limits.
- **OWASP WSTG** (owasp.org/www-project-web-security-testing-guide) — fingerprinting & information-gathering sections.
- Shodan `http.favicon.hash:<md5>` — identifying default panels (Tomcat, Jenkins, Grafana, Spring Boot) even behind CDN/WAF.
- NVD API (services.nvd.nist.gov) + GitHub Advisory Database — version → CVE mapping.

## Tool ecosystem (stable, maintained)

- ProjectDiscovery suite (subfinder, amass alternative httpx, dnsx, nuclei, katana, urlfinder, shuffledns, alterx) — docs.projectdiscovery.io.
- tomnomnom's tools (gau, waybackurls, assetfinder, subjs, gf) — the Unix-pipe philosophy these skills assume.
