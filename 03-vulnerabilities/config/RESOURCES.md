# RESOURCES — config (misconfig-hunt, cache-attacks)

- OWASP A02:2025 Security Misconfiguration (#2 in 2025 ranking); WSTG config-management tests.
- CORS: reflected origin + credentials, null origin, wildcard-with-credentials.
- Cache (sub-skill `cache-attacks`): PortSwigger "Web Cache Entanglement" paper (cache-key bugs, parameter cloaking, fat GET) + Web Cache Deception methodology; GitHub $10k fat-GET writeup; PortSwigger cache labs.
- Cloud buckets: cloud_enum + naming wordlists; admin panels/default creds via Shodan/Censys.
- Tools: securityheaders.com, nuclei misconfig templates (detect-only).
- Modern payload-level references (2024+): thehacker.recipes (web section) and HackTricks (book.hacktricks.xyz) for concrete per-tech payloads/bypasses; riramar's Web-Attack-Cheat-Sheet for quick vectors. Use them from reference.md, not as a reading list.
