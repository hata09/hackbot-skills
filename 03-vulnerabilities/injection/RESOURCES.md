# RESOURCES — injection (sqli, command-injection)

- OWASP Top 10 A05:2025 Injection + WSTG INPV (SQLi) — detection → DBMS fingerprint → channel (in-band/boolean/time/OOB).
- Tools: sqlmap (only after manual confirm; `--technique=B` safer), ghauri, Burp Collaborator/interactsh (OOB), PayloadsAllTheThings, commix.
- WAF bypass: inline comments, case randomization, double-encoding, newline separators, HPP.
- SSTI: engine polyglots (`${7*7}`, `{{7*7}}`, `<%=7*7%>`) + PayloadsAllTheThings SSTI.
- Writeups: high-payout SQLi on Hacktivity (TalkTalk / Heartland-class impact arguments).
