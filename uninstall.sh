#!/usr/bin/env bash
# english-skill uninstaller (Linux / macOS): removes the skills from every AI tool (global installs).
#
#   curl -o- https://raw.githubusercontent.com/jamacio/english-skill/main/uninstall.sh | bash
#   wget -qO- https://raw.githubusercontent.com/jamacio/english-skill/main/uninstall.sh | bash
#
# For a --project install, run inside that project:  install.sh <tool> --project --uninstall
set -euo pipefail

SKILLS=(english-a1 english-b1 english-c1)
SKILL_DIRS=(
  "$HOME/.claude/skills"     # Claude Code
  "$HOME/.copilot/skills"    # GitHub Copilot
  "$HOME/.agents/skills"     # OpenAI Codex
  "$HOME/.codex/skills"      # OpenAI Codex (older location)
)

for d in "${SKILL_DIRS[@]}"; do
  for s in "${SKILLS[@]}"; do
    if [[ -e "$d/$s" ]]; then rm -rf "${d:?}/$s"; echo "removed $d/$s"; fi
  done
  rmdir "$d" "$(dirname "$d")" 2>/dev/null || true   # only folders that are now empty
done

for s in "${SKILLS[@]}"; do         # Gemini CLI
  f="$HOME/.gemini/commands/$s.toml"
  if [[ -e "$f" ]]; then rm -f "$f"; echo "removed $f"; fi
done
rmdir "$HOME/.gemini/commands" "$HOME/.gemini" 2>/dev/null || true

if [[ -d "$HOME/english-skill-prompts" ]]; then  # exported files
  rm -rf "$HOME/english-skill-prompts"; echo "removed $HOME/english-skill-prompts"
fi

echo "english-skill removed."
