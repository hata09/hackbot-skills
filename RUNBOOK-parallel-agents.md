# RUNBOOK — Running agents in parallel (labs & official programs)

How to set up and run several agents at once against the same program without
stepping on each other. Everything below builds on the existing contracts:
`scope.json`, `outputs/`, `notes/`, `tasks/`, `session-resume`, `FLOW.md`.

## 0. Choosing the agent harness

Our skills follow the **Agent Skills open standard** (agentskills.io, SKILL.md +
progressive disclosure via `.agents/skills/`) — they load as-is into any compliant
harness. For multi-model (Mistral tokens + Claude) with parallel agents and shell:

- **Mistral Vibe CLI** (this repo's home): `~/.vibe/.env` holds `MISTRAL_API_KEY`;
  `~/.vibe/config.toml` adds any provider — example for an extra API-key provider
  (Anthropic API, OpenRouter, …):

  ```toml
  active_model = "mistral-large"
  [[providers]] name = "anthropic" api_base = "https://api.anthropic.com/v1"
    api_key_env_var = "ANTHROPIC_API_KEY" api_style = "anthropic" backend = "generic"
  [[models]] name = "claude-sonnet-4-5" provider = "anthropic" alias = "claude"
  ```

  Sub-agents (parallel hunts) are native. Run it on the machine where the labs are
  reachable (your server, or locally through the SSH reverse tunnel).
  Note: vendor CLIs generally accept **API keys**, not subscription logins — Claude
  Pro/Max login was pulled from most harnesses; use a Claude API key or OpenRouter.
- **OpenCode** (opencode.ai): `opencode.json` with several `providers`/`models`, a
  model **per agent**, reads `.agents/skills/` directly, native parallel agents.
  Good when you want explicit per-agent model routing.
- **OpenHands**: sandboxed, headless, CI-friendly — for unattended long runs.

Pick one harness per program copy; the repo + `setup-skills.sh` work identically in all.

**Sub-agent definitions** live in [`agents/`](agents/README.md): one adaptable file per
role (recon / enumeration / vuln-hunter per family / triage-report), each following the
3-pillar philosophy (what / tools+skills / outputs) with a `model:` **placeholder** to
fill per deployment — the repo stays model-agnostic.

## 1. One program = one repo copy

```bash
git clone <this-repo> <program-slug> && cd <program-slug>
./setup-skills.sh                       # expose skills to the agent runtime
# fill prompts/program-onboarding.md (policy URL, handle, contact email, specifics)
# and hand it to the agent -> scope-guard produces outputs/program/<slug>/scope.json
```

- **Official program**: onboarding prompt with the real policy URL; `scope-guard`
  extracts scope + `custom_headers` (mandated UA) + `rate_limits`. Non-negotiable.
- **Lab** (PortSwigger Academy, DVWA, Juice Shop): write a minimal lab `scope.json`
  yourself (example in README "Testing the skills on labs") with the lab host in scope.

## 2. Two topology options

### A. Shared clone, multiple agent sessions (simplest — labs & small programs)

One clone on a shared machine/filesystem; each agent runs as its own session
(tmux panes, Vibe sub-agents, separate terminals). Coordination is purely by files:

```
<program>/tasks/pending/<task>.json   ← agents claim a task (mv to doing/)
<program>/tasks/doing/<task>.json
<program>/tasks/done/<task>.json       ← result + outputs paths recorded
```

Rules: claim before you work (no duplicate testing); append-only `notes/`; every agent
runs `session-resume` at start; every action passes `scope.json` (scope-guard).

### B. One clone per agent + git merge (official programs, isolation)

```bash
# operator prepares the program repo once, pushes to a shared remote
# each agent:
git clone <program-remote> && cd <program-slug>
git checkout -b agent/<name>-<axis>     # e.g. agent/recon, agent/xss, agent/api
./setup-skills.sh
# ... work, commit outputs/ + notes/ on the branch ...
git push -u origin agent/<name>-<axis>
# operator merges branches into the program main; leads merge by id (dedupe), notes append
```

Use B when agents run on different machines or when you want reviewable isolation.
A git worktree per agent is *not* suitable for sharing `outputs/` (worktrees split the
working tree) — use it only for read-only reference checkouts.

## 3. Parallelization axes (pick one task per agent)

- By phase: one agent recon, one enumeration, one reporting (sequential handoff via outputs).
- By vuln family (03): one agent per family (xss, injection, access-control, ssrf, …)
  — each reads the shared 01/02 outputs + `app-map.json`, writes its own
  `outputs/vulns/<D>/<class>-leads.json`.
- By target shard: split `live-hosts.txt` across agents (round-robin), same family.

Task envelope (JSON in `tasks/pending/`):

```json
{ "id": "hunt-xss", "agent": "xss", "skill": "xss/reflected-xss",
  "inputs": ["outputs/recon/target.com/live-hosts.txt",
             "outputs/enumeration/target.com/params-all.txt",
             "outputs/enumeration/target.com/app-map.json"],
  "outputs": ["outputs/vulns/target.com/xss-leads.json"],
  "scope": "outputs/program/target-program/scope.json" }
```

## 3b. Same-lab parallel hunt (one clone, N agents on one target)

Concrete example — Juice Shop on `127.0.0.1:3000`, one shared clone, 4 hunter agents
at the same time (in Vibe: spawn child agents; elsewhere: tmux panes on the same repo):

```bash
cd juice-shop-lab && ./setup-skills.sh
# lab scope.json already declares 127.0.0.1:3000 in scope (README labs section)
# recon first (one agent), producing outputs/recon/127.0.0.1:3000/live-hosts.txt etc.
# then spawn one hunter per family, each with its agents/<role> file + task envelope:
for fam in xss injection access-control config; do
  cat > tasks/pending/hunt-$fam.json <<EOF
{ "id": "hunt-$fam", "agent": "vuln-hunter-agent", "family": "$fam",
  "inputs": ["outputs/enumeration/127.0.0.1:3000/app-map.json",
             "outputs/enumeration/127.0.0.1:3000/api-endpoints.txt",
             "outputs/enumeration/127.0.0.1:3000/params-all.txt"],
  "outputs": ["outputs/vulns/127.0.0.1:3000/$fam-leads.json"],
  "scope": "outputs/program/juice-shop/scope.json" }
EOF
done
# agents claim tasks (mv pending -> doing), hunt in parallel, write their own
# *-leads.json, move to tasks/done, append notes/ (append-only, no clobbering)
# parent then: merge all *-leads.json by id -> triage-findings -> report-write
```

Rules for same-target parallelism: distinct output files per agent (never shared-write),
append-only `notes/`, claim-before-work in `tasks/`, scope check on every request.
On a **lab** you can ignore rate limits; on an **official program** split
`global_rps` across the N running agents (section 4).

## 4. Rate-limit budget across agents

If the program caps at `global_rps: 50` and you run 4 agents, each agent gets
`50 / 4 ≈ 12 rps` (put the per-agent budget in its task envelope; scope-guard's
`rate_limits` are the ceiling). Back off on 429/503, log it in `notes/`.

## 5. Merge & review

1. After agents finish, merge `outputs/` (branches or shared clone).
2. Merge all `*-leads.json` by lead `id` (dedupe; keep highest score/confidence).
3. Run `triage-findings` on the merged set → `triaged-findings.json`.
4. Run `report-write` + `evidence-capture` per confirmed finding.
5. Re-run `session-resume` to produce the session brief for the next round.

## 6. Quickstart — single-host lab (OWASP Juice Shop on 127.0.0.1:3000)

```bash
# on the machine where the lab listens (or locally via your SSH reverse tunnel)
git clone <hackbot-skills-remote> juice-shop && cd juice-shop
./setup-skills.sh

mkdir -p outputs/program/juice-shop outputs/recon outputs/enumeration outputs/vulns outputs/report notes
cat > outputs/program/juice-shop/scope.json <<'EOF'
{
  "program": "juice-shop", "policy_url": "local lab (OWASP Juice Shop)",
  "scope_date": "2026-01-01",
  "in_scope": [{ "asset": "127.0.0.1:3000", "type": "host" }, { "asset": "localhost:3000", "type": "host" }],
  "out_of_scope": [], "exclusions": [],
  "rate_limits": { "global_rps": 1000, "scanner_rps": 200, "per_host_rps": 200, "burst": 50, "note": "local lab" },
  "custom_headers": { "User-Agent": "hackbot-lab-test (local lab)" },
  "forbidden_techniques": [], "testing_rules": { "accounts": "self-register on the lab" },
  "safe_harbor": "authorized local lab", "loaded_at": "2026-01-01T00:00:00Z"
}
EOF

# All tools at once: ./install-tools.sh (idempotent; prebuilt binaries preferred,
# go install fallback, pip venv for python tools, apt only with sudo). Then verify:
#   for t in subfinder httpx katana nuclei ffuf feroxbuster arjun; do which $t; done
# Manual/step-by-step prerequisites (if you prefer controlling each step):

# core tools for a first pass — prerequisites WITHOUT root:
# Go via official tarball, but GOROOT must NOT be ~/go (default GOPATH — extracting
# there corrupts builds with "unsafeTraceExpWriter redeclared" errors).
# If you already extracted into ~/go: mv ~/go ~/go-broken first.
cd /tmp && curl -LO https://go.dev/dl/go1.27.5.linux-amd64.tar.gz \
  && mkdir -p ~/opt && tar -C ~/opt -xzf go1.27.5.linux-amd64.tar.gz
cat >> ~/.bashrc <<'EOF'
export GOROOT=$HOME/opt/go
export GOPATH=$HOME/gopath
export PATH=$GOROOT/bin:$GOPATH/bin:$HOME/bin:$PATH
EOF
source ~/.bashrc && go env GOROOT GOPATH   # the two must differ
# pip without venv/ensurepip (Debian minimal): bootstrap pip per-user.
# On PEP 668 "externally-managed" systems, allow it (fine on a disposable lab server):
export PIP_BREAK_SYSTEM_PACKAGES=1
curl -sS https://bootstrap.pypa.io/get-pip.py -o /tmp/get-pip.py \
  && python3 /tmp/get-pip.py --user
python3 -m pip install --user arjun
# paramspider is NOT on PyPI under that name — install from its GitHub repo:
python3 -m pip install --user git+https://github.com/devanshbatham/ParamSpider.git   # optional, param-mining
# then the tools:
go install -v github.com/projectdiscovery/httpx/cmd/httpx@latest
go install -v github.com/projectdiscovery/katana/cmd/katana@latest
go install -v github.com/projectdiscovery/nuclei/v3/cmd/nuclei@latest
# NOTE: ffuf's cmd path changed in recent releases; if `go install` fails with
# "does not contain package .../cmd/ffuf", grab the prebuilt binary instead:
#   curl -L https://github.com/ffuf/ffuf/releases/latest/download/ffuf_2.3.0_linux_amd64.tar.gz \
#     | tar xz -C ~/bin ffuf  (adjust version/arch)
go install -v github.com/ffuf/ffuf/v2/cmd/ffuf@latest || true
go install github.com/tomnomnom/waybackurls@latest
go install -v github.com/projectdiscovery/subfinder/v2/cmd/subfinder@latest
# pip-based (param-mining, optional):
python3 -m pip install --user arjun
# paramspider is NOT on PyPI under that name — install from its GitHub repo:
python3 -m pip install --user git+https://github.com/devanshbatham/ParamSpider.git
# ALTERNATIVE without Go at all: download prebuilt binaries from each tool's GitHub
# releases page (projectdiscovery/httpx, ffuf/ffuf, ...) into ~/bin and export PATH=$HOME/bin:$PATH

# single-host lab flow (skip subdomain discovery): seed live-hosts, then run skills
mkdir -p outputs/recon/127.0.0.1:3000
echo "http://127.0.0.1:3000" > outputs/recon/127.0.0.1:3000/live-hosts.txt

vibe   # then, in the session:
#  "run session-resume, then tech-fingerprint, app-mapping, content-discovery,
#   param-mining, api-enumeration on http://127.0.0.1:3000 (scope: juice-shop)"
# then spawn vuln-hunter agents per family on the same clone (section 3b),
# finally triage-findings + report-write -> outputs/report/juice-shop/
```

Expected artifacts: `outputs/recon/127.0.0.1:3000/tech-fingerprint.json`,
`outputs/enumeration/127.0.0.1:3000/{app-map.json,api-endpoints.txt,params-all.txt}`,
`outputs/vulns/127.0.0.1:3000/<family>-leads.json`,
`outputs/report/juice-shop/<id>/{report.md,flow.md,evidence/}`.

## 6b. Resetting a lab instance (start a test from scratch)

```bash
# Docker (Juice Shop official image, WebGoat, DVWA, bWAPP):
docker rm -f juice-shop            # kill + remove container (state gone)
docker run -d -p 3000:3000 bkimminich/juice-shop   # fresh instance
# or with a named volume, wipe it too: docker volume rm <vol>

# Source / npm install (Juice Shop from source):
pkill -f "node.*juice-shop" || true
rm -rf data/                       # Juice Shop's local state dir (sqlite etc.)
npm start                          # fresh instance, 118 challenges unsolved

# Repo side (hackbot-skills copy for this lab): keep scope.json, wipe the rest
cd juice-shop-lab
mkdir -p archive/$(date +%F-%H%M)
mv outputs notes archive/$(date +%F-%H%M)/ 2>/dev/null
mkdir -p outputs/program/juice-shop outputs/recon outputs/enumeration outputs/vulns outputs/report notes
cp archive/$(date +%F-%H%M)/outputs/program/juice-shop/scope.json outputs/program/juice-shop/ 2>/dev/null
# re-seed live-hosts
echo "http://127.0.0.1:3000" > outputs/recon/127.0.0.1:3000/live-hosts.txt 2>/dev/null || { mkdir -p outputs/recon/127.0.0.1:3000; echo "http://127.0.0.1:3000" > outputs/recon/127.0.0.1:3000/live-hosts.txt; }
```

Rule: archive (never delete) previous `outputs/` + `notes/` — they are the memory that
`session-resume` reads; a "fresh test" means a fresh tree, not lost history.

## 7. CLI permissions: allow-all on labs, safeguards everywhere

On a **lab**, silence the constant approval prompts in Vibe (`~/.vibe/config.toml`):
allow the tools your agents need, and keep explicit safeguards for the dangerous
class of actions — never blanket-disable review on a real program:

```toml
# lab profile: allow execution tools, keep hard stops
[permissions]
"shell" = "allow"            # agents run tools without asking (lab only!)
"file_write" = "allow"
"web_fetch" = "allow"
# safeguards that still trigger:
"shell:git push" = "ask"
"shell:git * --force*" = "deny"
"shell:rm -rf*" = "deny"
"shell:curl * | sh" = "ask"
```

Semantic safeguard stays regardless of CLI permissions: every action still passes
`scope-guard` (`scope.json`) — CLI permissions are UX, scope is policy. On official
programs, keep `shell` at `ask` for anything outside `outputs/` and `notes/`.

## 8. Safety checklist (official programs)

- [ ] Policy loaded via onboarding prompt; `scope.json` has `scope_date`, wildcards, exclusions.
- [ ] `custom_headers` (mandated User-Agent) applied by every agent to every request.
- [ ] Rate budget split and respected; 429/503 → backoff.
- [ ] Forbidden techniques list enforced (no DoS, no social engineering…).
- [ ] Every agent ran `session-resume`; no covered ground re-tested.
- [ ] Secrets redacted in all outputs; evidence minimal (PoC only).
