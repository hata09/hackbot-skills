---
name: chain-hunt
description: After each confirmed finding, think in chains: use it as a foothold to pivot — XSS→admin actions/ATO, SSRF→metadata→internal services, info-leak→creds→auth bypass, LFI→RCE, open redirect→OAuth code theft, low-severity→critical. Produce attack-path graphs. Use when the task mentions "chaining", "chain", "foothold", "pivot", "escalate impact", "attack path".
---

# chain-hunt

A lone medium is a medium; chained, it's a critical. After every confirmed finding, ask: "what does this unlock?" — a stored XSS in an admin panel becomes account takeover (auto-CSRF the admin's actions); SSRF becomes cloud-metadata creds → internal pivot; an info-leak of tokens/keys becomes auth bypass; an open redirect becomes OAuth code theft; LFI becomes RCE via log/phar chains; a low-priv IDOR becomes data dump. The skill builds **attack-path graphs** from the confirmed findings: nodes = findings/footholds, edges = "enables", and ranks chains by end impact. Each proposed chain gets a minimal PoC of the *last* link only (the earlier links are already confirmed) — never re-exploit what's proven.

## Scope guard

Load `scope.json` via `scope-guard`; every link of the chain must be in-scope; rate limits + custom headers apply; benign payloads; own accounts only. A chain that requires a forbidden technique (DoS, social engineering) is dropped even if technically valid.

## Run

1. Input: `triaged-findings.json` (confirmed) + `app-map.json` (services/trust boundaries) + `tech-fingerprint.json`.
2. For each finding, list what it gives: session/cookie, admin context, internal network reach, creds/keys, file read/write, code exec, redirect control, user identity.
3. Build the graph: connect finding → asset it unlocks → next finding/technique that consumes it (e.g. SSRF → 169.254.169.254 → IAM creds → S3/internal API → data). Mark each edge with the consuming skill.
4. Rank chains by (end impact × feasibility); keep top chains.
5. Prove the chain minimally: the final link's PoC only, referencing the earlier confirmed findings as prerequisites.
6. Write the chain as an ASCII attack-path graph in the report (like `flow.md`) + curl sequence.
7. Output leads with `chain` field; severity = end-of-chain impact.

## Outputs

Under `outputs/vulns/<D>/`: `chains.md` (ASCII attack-path graphs), `chain-leads.json` (`[{ "chain": ["finding-ids"], "path": "SSRF→metadata→creds→S3", "end_impact", "proof", "severity_hint" }]`); append to `notes/`.

**Feeds**: chained leads → `04-reporting/triage-findings` with end-of-chain severity. Details: `reference.md`; examples: `examples.md`.
