# RESOURCES — disclosure (info-leak)

- OWASP A02:2025 (exposure) + WSTG info-gathering; CWE-200/209/532/538.
- Classes: JS secrets (SecretFinder/TruffleHog/gitleaks), source maps (`.js.map`), exposed VCS dirs (git-dumper), stack traces, internal data in headers/bodies, public-repo secrets, user enumeration via response diffs.
- Writeups: paid reports for exposed .git / S3 / source maps on Hacktivity — study how impact was argued (what the leak unlocked).
- Modern payload-level references (2024+): thehacker.recipes (web section) and HackTricks (book.hacktricks.xyz) for concrete per-tech payloads/bypasses; riramar's Web-Attack-Cheat-Sheet for quick vectors. Use them from reference.md, not as a reading list.
