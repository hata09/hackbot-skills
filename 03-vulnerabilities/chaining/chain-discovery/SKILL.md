---
name: chain-discovery
description: Deep per-finding chain research — for every confirmed vuln, reason hard about what it unlocks and search public writeup/exploit corpora (HackTricks, PayloadsAllTheThings, H1 reports, CVE/GitHub advisories, PortSwigger, bug bounty writeups) to DISCOVER chains nobody proposed, then validate feasibility link by link. Use when the task mentions "chain discovery", "attack path research", "find chains in writeups", "novel chaining", "deep dive per finding".
---

# chain-discovery

`chain-hunt` chains what you already found; this skill hunts for chains you haven't thought of. For **every confirmed finding**, run a deep, structured reflection: what primitive does it give (read/write/exec/redirect/session/internal-reach/creds), which known attack patterns consume that primitive, and — crucially — search public corpora (bug bounty writeups, HackerOne disclosed reports, HackTricks, PayloadsAllTheThings, CVE/GitHub advisories, PortSwigger research, CTF writeups) for *documented chains* that match the target's stack (`tech-fingerprint.json`). A chain is only kept if **every link is in scope, uses an allowed technique, and is feasible on this target** — a pretty writeup chain that needs out-of-scope assets or forbidden techniques is recorded as "rejected: reason", not reported.

## Scope guard

Load `scope.json` via `scope-guard` first. Research is read-only (web/docs), but any validation request against the target obeys scope + rate limits + custom headers. Refuse any chain with an out-of-scope link.

## Run

1. Input: `triaged-findings.json` (confirmed only) + `tech-fingerprint.json` + `app-map.json`.
2. Per finding: write the primitive it yields, then list candidate consumers (foothold table in `reference.md`).
3. Search the corpora (queries in `reference.md`) for chains consuming that primitive **and** matching the detected stack/version; log every source URL in `notes/`.
4. For each candidate chain: check link-by-link feasibility (exists on target? version vulnerable? in scope? technique allowed? auth reachable?) → keep / reject-with-reason.
5. Rank kept chains by end impact; merge with `chain-hunt` output (dedupe by root-cause path).
6. Prove minimally: last link only, referencing confirmed findings as prerequisites.

## Outputs

Under `outputs/vulns/<D>/`: `chain-discovery.md` (per-finding reflection + candidate chains + sources), `discovered-chains.json` (`[{ chain, source_urls, links:[{skill,feasible,why}], status: kept|rejected, reason, severity_hint }]`); append sources + dead ends to `notes/`.

**Feeds**: kept chains → `04-reporting/triage-findings` / `report-write`. Details: `reference.md`; examples: `examples.md`.
