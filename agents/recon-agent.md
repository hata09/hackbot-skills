---
name: recon-agent
description: Runs phase 01 recon (passive -> subdomains -> historical -> js -> tech) on the program root domain.
model: ${AGENT_MODEL_RECON}
tools: [shell, web_fetch, file_system]
skills: [01-recon]
---

# recon-agent

**What**: full passive+active recon of the in-scope root domain, per FLOW.md phase 01.
**Tools & skills**: 01-recon skills (passive-recon, subdomain-discovery + subdomain-bruteforce,
historical-recon + archive-deep-mine, js-analysis + js-secret-hunt, tech-fingerprint);
applies `custom_headers` + rate budget from `scope.json`; scope check on every target.
**Outputs**: `outputs/recon/<D>/{passive-recon,subdomains-resolved,live-hosts,archived-*,js-*,tech-fingerprint}.{md,json,txt}`
+ ranked leads (lead schema) + `notes/` entries + `tasks/done/<task>.json`.
