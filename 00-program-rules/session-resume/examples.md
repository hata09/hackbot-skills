# session-resume — Examples

## Example 1 — Session start on an existing program copy

```bash
cd <program-slug>   # repo cloned per program
P=target-program
# 1. scope in force
jq '{scope_date, in_scope, rate_limits, custom_headers}' outputs/program/$P/scope.json
# 2. what exists
ls -R outputs/ | head -40
# 3. recent history + dead ends
tail -30 notes/session-*.md
# 4. open leads
jq -r 'sort_by(-.score) | .[:10][] | "\(.id) \(.score) \(.auth_required) \(.title)"' \
  outputs/vulns/target.com/*-leads.json 2>/dev/null
# 5. write the brief
# -> outputs/report/$P/session-brief-$(date +%F).md  (template in reference.md)
# 6. continue: next skill per FLOW.md
```

## Example 2 — Spawning a sub-agent with a file-path handoff

```bash
mkdir -p tasks/pending tasks/done
cat > tasks/pending/hunt-idor.json <<EOF
{ "subagent": "idor-hunt", "inputs": [
    "outputs/enumeration/target.com/api-endpoints.txt",
    "outputs/enumeration/target.com/params-all.txt",
    "outputs/enumeration/target.com/app-map.json"],
  "outputs": ["outputs/vulns/target.com/idor-leads.json"],
  "scope": "outputs/program/target-program/scope.json" }
EOF
# sub-agent runs, writes its outputs, moves task to tasks/done/; parent merges leads by id
```
