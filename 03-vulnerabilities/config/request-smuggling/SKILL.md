---
name: request-smuggling
description: Find HTTP request smuggling (desync) between front-end and back-end on in-scope hosts — CL.TE / TE.CL / TE.TE / H2.CL / 0.CL (Expect: 100-continue) vectors, confirmed with time-delay or OOB, then weaponized (cache poisoning, ACL bypass, response queue poisoning). Use when the task mentions "request smuggling", "CL.TE", "desync", "HTTP/2 smuggling".
---

# request-smuggling

Smuggling works when front-end and back-end disagree on where a request body ends: one honors Content-Length, the other Transfer-Encoding — the second request of a smuggled pair is interpreted as a new request from the next user on that socket. The 2024-2025 frontier adds `Expect: 100-continue` (0.CL, CVE-2025-32094), chunk extensions (CVE-2025-55315), and H2→H1 downgrade (H2.CL). Methodology per target: detect desync safely (time-delay probe — a 10s delay on the second request proves the back-end is waiting for a body the front-end already closed), identify the exact vector, then weaponize carefully: prefix-smuggling to poison the next victim's request (cache poisoning handoff to `cache-attacks`, ACL bypass, password-reset poisoning via Host header). Only test in-scope hosts; desync tests affect shared sockets — keep them minimal and off-peak.

## Scope guard

Load `scope.json` via `scope-guard`; in-scope hosts only. Destructive desync on shared production sockets can affect other users — detection probes only (time-delay), weaponization PoC on your own requests; respect rate limits; stop on 429/5xx anomalies and log.

## Run

1. Input: front-end/back-end pairs from `tech-fingerprint.json` + headers (CDN/WAF: Cloudflare, Akamai, Varnish, HAProxy, nginx...) — each has known desync CVEs/behaviors.
2. Detect: send CL.TE probe with a second smuggled request that triggers a time delay (`GET /?x=<sleep>` via smuggled `Content-Length` mismatch); a delayed response to the *next* normal request = desync.
3. Identify vector: CL.TE, TE.CL, TE.TE (obfuscated TE headers), H2.CL/H2.TE (HTTP/2 to H1 backend), 0.CL (Expect), chunk-extension.
4. Weaponize (minimal): smuggle a prefix to poison the queue (response queue poisoning → victim gets your response), or smuggle `GET /admin` to test ACL bypass, or poison cache (handoff `cache-attacks`), or Host-header password-reset poisoning.
5. Tools: Burp Turbo Intruder / HTTP Request Smuggler extension (Pro), smuggler.py (defparam), raw sockets via python for H2. Confirm each with time-delay before weaponizing.
6. Rank **Leads** (target, vector, desync proof, weaponization, severity_hint) in report + JSON.

## Outputs

Under `outputs/vulns/<D>/`: `smuggling-targets.txt`, `request-smuggling-leads.json` (`[{ "host", "front", "back", "vector", "desync_proof", "weaponization", "severity_hint" }]`), `request-smuggling.md` (with Leads); append to `notes/`.

**Feeds**: confirmed leads → `04-reporting/triage-findings`. Details: `reference.md`; examples: `examples.md`.
