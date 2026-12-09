# RESOURCES — business-logic (logic-flaws, race-conditions)

- OWASP A04 Insecure Design + WSTG 10-Business-Logic-Testing; "Business Logic Flaws: A Bug Hunter's Handbook" (InfoSec Write-ups) — tamper checklist (negative/fractional/zero/type confusion, HPP, mass assignment, boolean flips).
- Race conditions (sub-skill `race-conditions`): PortSwigger "Smashing the state machine" (single-packet attack, 4-10x timing), Turbo Intruder `race-single-packet-attack`; TOCTOU on redeem/transfer/vote/checkout/one-time tokens.
- HackerOne data: logic bugs ≈ 45% of payout dollars in crypto programs — the class scanners miss most.
- Modern payload-level references (2024+): thehacker.recipes (web section) and HackTricks (book.hacktricks.xyz) for concrete per-tech payloads/bypasses; riramar's Web-Attack-Cheat-Sheet for quick vectors. Use them from reference.md, not as a reading list.
