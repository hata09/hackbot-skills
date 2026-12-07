# Program onboarding prompt (fill the blanks, then hand to the agent)

Use this prompt at the start of every new program. The repo is copied once per
program (`git clone hackbot-skills <program-slug>`), so all `notes/` and `outputs/`
stay program-specific.

---

You are starting a bug bounty engagement on **<PROGRAM_NAME>**.

- Program page / policy URL: **<POLICY_URL>** (HackerOne / Bugcrowd / Intigriti / YesWeHack / private)
- My handle on the platform: **<HANDLE>**
- Contact email for the mandated User-Agent: **<CONTACT_EMAIL>**
- Known program specifics (optional): **<e.g. "requires X-BugBounty header, max 10 rps scanners, no DoS">**

Do this, in order:

1. Run the `scope-guard` skill: fetch/read the policy at <POLICY_URL>, extract scope into
   `outputs/program/<program-slug>/scope.json` + `scope.md` — in-scope assets, wildcards,
   exclusions, rate limits (global/scanner/per-host/burst), **custom_headers** (mandated
   User-Agent with <CONTACT_EMAIL>, identifying header with <HANDLE>), forbidden
   techniques, testing rules, safe harbor, disclosure rules. Refuse anything not in scope.
2. Run the `policy-summarize` skill on the same policy → `policy-checklist.md` +
   `checklist.json` (bounty table, not-rewarded classes, disclosure timeline). List open
   questions in `open_questions` — ask me before acting on them.
3. Install the tools needed for the first skills (per-skill `reference.md`): Go >= 1.22,
   then the ProjectDiscovery suite and others as you go.
4. Apply `custom_headers` and `rate_limits` from `scope.json` to EVERY tool run this session.
5. Start recon: `passive-recon` → `subdomain-discovery` → … Log everything in
   `notes/session-<date>.md`; never re-fetch what is already logged.

Report back: scope summary, rate limits + custom headers in force, open questions, and
the first recon outputs.
