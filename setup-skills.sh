#!/usr/bin/env bash
# setup-skills.sh — expose phase skill folders to the Vibe CLI (.agents/skills/).
# Run from the repo root on a Linux/macOS machine:  ./setup-skills.sh
set -euo pipefail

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
if [ -f assets/vibe-config.lab.toml ]; then
  mkdir -p .vibe
  if [ -f .vibe/config.toml ] && ! cmp -s assets/vibe-config.lab.toml .vibe/config.toml; then
    cp .vibe/config.toml .vibe/config.toml.bak
    echo "backed up existing .vibe/config.toml -> .vibe/config.toml.bak"
  fi
  cp assets/vibe-config.lab.toml .vibe/config.toml
  echo "installed lab config: .vibe/config.toml (smart-approve + tool allowlist + denylist)"
fi
for entry in '.vibe/' 'outputs/' 'notes/' 'tasks/'; do
  grep -qxF "$entry" .gitignore 2>/dev/null || echo "$entry" >> .gitignore
done

# ── run folders: everything the agents write during a run lives here ───────
mkdir -p outputs/program notes tasks/pending tasks/doing tasks/done
echo "run folders ready: outputs/ notes/ tasks/{pending,doing,done}"

echo "Done. Vibe CLI now discovers the skills in .agents/skills/ and runs without"
echo "permission prompts on hunting tools (destructive actions still guarded)."
