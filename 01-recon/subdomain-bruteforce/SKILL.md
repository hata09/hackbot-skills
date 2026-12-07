---
name: subdomain-bruteforce
description: Sub-skill of subdomain-discovery — active DNS brute force of an in-scope domain (wordlists, permutation generation, wildcard filtering, rate limits, shuffledns/puredns+massdns). Invoke only when subdomain-discovery has confirmed the program policy allows brute force.
---

# subdomain-bruteforce (sub-skill of `subdomain-discovery`)

**What**: generate and resolve candidate subdomains actively, filter wildcard noise, merge into `subdomains-resolved.txt`.

**Outputs**: written into the parent's dir `outputs/recon/<D>/` — `brute-base.txt`, `brute-perms.txt`, merged `subdomains-resolved.txt`; counts logged in `notes/`.

## Scope guard

Run only if `subdomain-discovery` logged that active brute force is allowed for `D` (in scope, policy permits, rate limit known). Otherwise refuse.

## Run

1. Wordlist: `~/wordlists/dns-Jhaddix.txt` or commonspeak2; optional permutations via `alterx`/`dnsgen` on already-found subs.
2. Resolve with public resolvers (`1.1.1.1, 8.8.8.8, 9.9.9.9` in `resolvers.txt`) — never the target's authoritative NS:
   - `shuffledns -d D -w wordlist.txt -r resolvers.txt -threads 40 -o brute-resolved.txt` (wildcard-aware), or
   - `puredns bruteforce wordlist.txt D -r resolvers.txt -w brute-resolved.txt` (massdns engine).
3. Filter wildcard IPs recorded in step 3 of `subdomain-discovery` out of the results.
4. Merge: `cat subdomains-resolved.txt brute-resolved.txt | sort -u > subdomains-resolved.txt`.
5. Log counts, wordlist, rate used in `notes/`; hand the merged list back to `subdomain-discovery` step 6 (httpx).

Install commands for shuffledns/puredns/massdns/alterx: `subdomain-discovery/reference.md`.
