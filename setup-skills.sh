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

echo "Done. Vibe CLI now discovers the skills in .agents/skills/."
