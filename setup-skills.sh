#!/usr/bin/env bash
# setup-skills.sh — expose phase skill folders to the Vibe CLI (.agents/skills/),
# install the right Vibe config + run folders.
# Usage (from the repo root, Linux/macOS):
#   ./setup-skills.sh lab                 # local lab (permissive, denylist-guarded)
#   ./setup-skills.sh program <slug>      # real bug bounty program (scope-guard hook on)
set -euo pipefail

MODE="${1:-lab}"
SLUG="${2:-}"

cd "$(dirname "$0")"
mkdir -p .agents/skills

PHASES=(
  00-program-rules
  01-recon
  02-enumeration
  03-vulnerabilities
  04-reporting
)

for phase in "${PHASES[@]}"; do
  target=".agents/skills/${phase}"
  if [ -L "$target" ]; then
    rm "$target"
  fi
  ln -s "$(pwd)/${phase}" "$target"
  echo "linked: ${phase} -> ${target}"
done

# keep the links local-only, not in git
if ! grep -qxF '.agents/' .gitignore 2>/dev/null; then
  echo '.agents/' >> .gitignore
  echo "added .agents/ to .gitignore"
fi

# ── project-local Vibe config (no permission prompts during hunting runs) ──
# Installed as .vibe/config.toml. The folder must be trusted by Vibe for
# project-local config to load: first launch prompts, or use `vibe --trust`,
# or manage via /trusted-folders.
mkdir -p .vibe
case "$MODE" in
  lab)
    CFG=assets/vibe-config.lab.toml
    if [ -f "$CFG" ]; then
      if [ -f .vibe/config.toml ] && ! cmp -s "$CFG" .vibe/config.toml; then
        cp .vibe/config.toml .vibe/config.toml.bak
        echo "backed up existing .vibe/config.toml -> .vibe/config.toml.bak"
      fi
      cp "$CFG" .vibe/config.toml
      echo "installed LAB config: .vibe/config.toml (bash permission=always + allowlist + denylist)"
    fi
    # lab copies also declare a scope.json -> wire the scope-guard hook too, so
    # even with permission=always, out-of-scope targets are denied live.
    if [ -f assets/scope-guard-hook.sh ]; then
      cp assets/scope-guard-hook.sh .vibe/scope-guard-hook.sh
      chmod +x .vibe/scope-guard-hook.sh
      cp assets/hooks.program.toml .vibe/hooks.toml
      mkdir -p outputs/review-queue
      echo "scope-guard hook wired in lab mode as well (.vibe/hooks.toml)"
    fi
    ;;
  program)
    [ -z "$SLUG" ] && { echo "usage: $0 program <slug>"; exit 1; }
    CFG=assets/vibe-config.program.toml
    if [ -f "$CFG" ]; then
      if [ -f .vibe/config.toml ] && ! cmp -s "$CFG" .vibe/config.toml; then
        cp .vibe/config.toml .vibe/config.toml.bak
        echo "backed up existing .vibe/config.toml -> .vibe/config.toml.bak"
      fi
      cp "$CFG" .vibe/config.toml
      echo "installed PROGRAM config: .vibe/config.toml (smart-approve + strict denylist)"
    fi
    # wire the scope-guard pre_tool hook
    cp assets/scope-guard-hook.sh .vibe/scope-guard-hook.sh
    chmod +x .vibe/scope-guard-hook.sh
    cp assets/hooks.program.toml .vibe/hooks.toml
    mkdir -p "outputs/program/$SLUG" outputs/review-queue
    echo "scope-guard hook wired: .vibe/hooks.toml + .vibe/scope-guard-hook.sh"
    echo "program folder ready: outputs/program/$SLUG/ (scope.json goes here) + outputs/review-queue/"
    ;;
  *) echo "unknown mode: $MODE (use 'lab' or 'program <slug>')"; exit 1;;
esac
for entry in '.vibe/' 'outputs/' 'notes/' 'tasks/'; do
  grep -qxF "$entry" .gitignore 2>/dev/null || echo "$entry" >> .gitignore
done

# ── run folders: everything the agents write during a run lives here ───────
mkdir -p outputs/program notes tasks/pending tasks/doing tasks/done
echo "run folders ready: outputs/ notes/ tasks/{pending,doing,done}"

echo "Done. Vibe CLI now discovers the skills in .agents/skills/ and runs without"
echo "permission prompts on hunting tools (destructive actions still guarded)."
