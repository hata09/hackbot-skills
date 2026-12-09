# request-smuggling — Reference: vectors, probes, tools

Load on demand. PortSwigger HTTP request smuggling topic + research (Albinowax/Kettle "Desync Endgame", James Kettle), CVEs 2024-2025.

## Vector table

| Vector | Idea | Probe |
|---|---|---|
| CL.TE | front CL, back TE | CL + TE, smuggled prefix in TE chunk |
| TE.CL | front TE, back CL | TE + CL |
| TE.TE | obfuscated TE header (`Transfer-Encoding : chunked`, `XTransfer-Encoding`) | variants |
| H2.CL / H2.TE | HTTP/2 front, H1 back | H2 request with CL / TE after downgrade |
| 0.CL | `Expect: 100-continue` mishandled (CVE-2025-32094) | Expect header, front treats body as 0 |
| chunk-extension | CVE-2025-55315 (F5) | `Transfer-Encoding: chunked\r\nX: 0\r\n\r\n...` |

## Safe detection

Time-delay: smuggle a second request whose handler sleeps 10s; if the NEXT normal request is delayed ~10s → desync confirmed. Never weaponize on shared sockets beyond your own requests.

## Tools

Burp Turbo Intruder + HTTP Request Smuggler (Pro), `smuggler.py` (defparam), python raw sockets / h2 for H2 vectors, collaborator for OOB confirmation.

## Weaponization (minimal)

Response queue poisoning (victim gets attacker's response), prefix smuggling → cache poisoning (handoff `cache-attacks`), ACL bypass (`GET /admin` smuggled), Host-header password-reset poisoning.

## Modern variants (2024+)

- **HTTP/2 desync**: H2→H1 proxy downgrade (James Kettle's h2.CL / h2.TE), smuggling via `:path`/pseudo-headers; test front-end H2 support first (`httpx -http2` / curl `--http2-prior-knowledge`).
- **Detection**: timing-based (response delay on queued second request), differential (smuggled prefix appears in next response), OOB via Collaborator on smuggled Host.
- Always confirm with a benign marker (e.g. `X: x` reflected in your own next response), never with destructive payloads; policy-gated — some programs forbid smuggling tests.

## Best-in-field reading

See `../RESOURCES.md` (config).
