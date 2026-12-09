---
name: recon-loop
description: Iterative recon/enumeration loop — run a pass, mine the results for NEW seeds (permutations, new wordlists from JS/app vocabulary, ASN/CT expansions, archived diffs), feed them back, repeat until fixpoint (no new hosts/endpoints/params). Use when the task mentions "recon loop", "iterate recon", "deep recon", "keep digging" or "until nothing new".
---

# recon-loop

A single recon pass is never complete: every result is a seed for the next pass. The loop is: run 01+02 → extract new targets (subdomain permutations via alterx/dnsgen, new params from fresh JS, new paths from archived-vs-live diffs, ASN/CT expansions, third-party assets) → merge into the working lists → re-run only the *new* surface → stop at fixpoint (a full pass adds nothing). Advanced sources for deep passes: ProjectDiscovery Chaos dataset, GitHub code search (org repos, leaked keys/hostnames), VirusTotal/SecurityTrails/Censys (API keys), multi-level crt.sh (`%.%.D`), ASN↔CIDR (asnmap), URLScan. Log each iteration in `notes/` with what it added.

## Scope guard

Load `scope.json` via `scope-guard`; every new seed must still match scope (wildcards/exclusions) before use — third-party assets found in JS/CT are noted, not tested. Rate limits + custom headers apply to every iteration.

## Run

1. Baseline: run the 01/02 pipeline once; snapshot counts (hosts, endpoints, params, paths).
2. Iteration N: mine outputs for new seeds — `alterx`/`dnsgen` on found subs; JS-derived words as fuzz wordlists; `archived-not-live.txt`; Chaos/OTX/VT lookups; ASN expansion of resolved IPs.
3. Scope-check each seed against `scope.json`; keep only in-scope.
4. Re-run the relevant skill on the NEW seeds only (dnsx/httpx/ffuf/js-analysis).
5. If new in-scope hosts/endpoints/params > 0 → merge and go to 2; else fixpoint → stop.
6. Write `outputs/recon/<D>/recon-loop.md`: per-iteration table (seeds added, new findings, source) + final counts + ranked **Leads** (lead schema).

## Outputs

`outputs/recon/<D>/recon-loop.md` + `recon-loop.json` (`iterations: [{n, seeds_added, new_hosts, new_endpoints, new_params, sources}]`, `fixpoint: true`, leads); append per-iteration entries to `notes/`.

**Feeds**: the merged, fixpoint-state lists are the inputs for 02/03. Details: `reference.md`; examples: `examples.md`.
