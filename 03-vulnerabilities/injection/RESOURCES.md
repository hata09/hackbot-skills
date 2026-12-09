# RESOURCES — injection (sqli, command-injection)

- OWASP Top 10 A05:2025 Injection + WSTG INPV (SQLi) — detection → DBMS fingerprint → channel (in-band/boolean/time/OOB).
- Tools: sqlmap (only after manual confirm; `--technique=B` safer), ghauri, Burp Collaborator/interactsh (OOB), PayloadsAllTheThings, commix.
- WAF bypass: inline comments, case randomization, double-encoding, newline separators, HPP.
- SSTI: engine polyglots (`${7*7}`, `{{7*7}}`, `<%=7*7%>`) + PayloadsAllTheThings SSTI.
- Writeups: high-payout SQLi on Hacktivity (TalkTalk / Heartland-class impact arguments).
- Modern payload-level references (2024+): thehacker.recipes (web section) and HackTricks (book.hacktricks.xyz) for concrete per-tech payloads/bypasses; riramar's Web-Attack-Cheat-Sheet for quick vectors. Use them from reference.md, not as a reading list.
