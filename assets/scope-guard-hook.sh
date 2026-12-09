#!/usr/bin/env bash
# assets/scope-guard-hook.sh — pre_tool hook: enforce scope.json + policy on every
# shell command before it runs. Wired in .vibe/hooks.toml by setup-skills.sh
# (program mode). Reads the hook payload on stdin (see vibe hooks spec):
#   {"tool_input": {"command": "..."}, "cwd": "...", ...}
#
# Behavior:
#   - extract candidate hosts/URLs from the command (curl/wget/ffuf/katana/...)
#   - load scope.json from <cwd>/outputs/program/*/scope.json
#   - host NOT in in_scope (and not obviously local tooling) -> decision: deny
#   - command matches forbidden_techniques patterns -> allow, but append to
#     outputs/review-queue/actions.jsonl for post-run review by guardian-agent
#   - otherwise exit 0 with no output (pass through)
set -uo pipefail

payload=$(cat)
cmd=$(printf '%s' "$payload" | jq -r '.tool_input.command // empty' 2>/dev/null)
cwd=$(printf '%s' "$payload" | jq -r '.cwd // empty' 2>/dev/null)
[ -z "$cmd" ] && exit 0

# Hard deny: destructive commands are refused even under auto-approve
# (auto-approve skips allowlists/denylists, so the hook is the real guard).
if printf '%s' "$cmd" | grep -qE 'rm -rf|rm -fr|git push --force|git push -f|git reset --hard|git clean -fd|(^|[^a-z])sudo |mkfs|dd if=|shutdown|reboot|docker rm|docker system prune|chmod -R 777|> /dev/sd'; then
  printf '{"decision":"deny","reason":"destructive command blocked by scope-guard hook"}'
  exit 0
fi

# find the active program scope
scope_file=$(ls "$cwd"/outputs/program/*/scope.json 2>/dev/null | head -1)
[ -z "$scope_file" ] && exit 0   # no program declared yet -> pass (onboarding phase)

in_scope=$(jq -r '.in_scope[].asset' "$scope_file" 2>/dev/null)
forbidden=$(jq -r '[.forbidden_techniques[]?] | join("|")' "$scope_file" 2>/dev/null)

# extract hosts from URLs in the command
hosts=$(printf '%s' "$cmd" | grep -oE 'https?://[^/"'"'"' ]+' | sed -E 's#https?://##' | cut -d: -f1 | sort -u)
# also bare domain-looking tokens after -d/-u flags
hosts="$hosts $(printf '%s' "$cmd" | grep -oE '\b([a-z0-9-]+\.)+[a-z]{2,}\b' | sort -u)"

violated=""
for h in $hosts; do
  # skip obvious non-targets
  case "$h" in localhost|127.0.0.1|0.0.0.0|example.com|*.local) continue;; esac
  if ! printf '%s\n' "$in_scope" | grep -qFx "$h" && ! printf '%s\n' "$in_scope" | grep -qE "(^|\.)$h(:[0-9]+)?$"; then
    # allow if some in-scope asset is a suffix match (wildcard scope)
    if ! printf '%s\n' "$in_scope" | grep -qE "\*\.$h$|\.$h$"; then
      violated="$violated $h"
    fi
  fi
done

if [ -n "$violated" ]; then
  printf '{"decision":"deny","reason":"out of scope per scope.json: %s"}' "$violated"
  exit 0
fi

# forbidden techniques -> queue for post-run review (allowed to run, flagged)
if [ -n "$forbidden" ] && printf '%s' "$cmd" | grep -qiE "$forbidden"; then
  mkdir -p "$cwd/outputs/review-queue"
  jq -n --arg cmd "$cmd" --arg cwd "$cwd" --argjson ts "$(date +%s)" \
    '{ts:$ts, cwd:$cwd, command:$cmd, reason:"matches forbidden_techniques in scope.json — review after run"}' \
    >> "$cwd/outputs/review-queue/actions.jsonl"
fi

exit 0
