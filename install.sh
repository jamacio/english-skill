#!/usr/bin/env bash
# Install the english-skill skills (english-a1, english-b1, english-c1) into an AI assistant.
#
# Usage:
#   ./install.sh [TOOL] [--project] [--uninstall]
#
# TOOL:
#   claude   (default) Claude Code skills   global: ~/.claude/skills    --project: ./.claude/skills
#   copilot  GitHub Copilot (VS Code)       always in the current project: ./.github/skills + ./.github/prompts
#            add --global for Copilot CLI:  ~/.copilot/skills
#   codex    OpenAI Codex CLI skills        global: ~/.codex/skills
#   gemini   Gemini CLI custom commands     global: ~/.gemini/commands  --project: ./.gemini/commands
#   export   Plain prompt files for ChatGPT, Gemini web, Copilot web or any chat: ./english-skill-prompts/
#
# Examples:
#   ./install.sh                     # Claude Code, all projects
#   ./install.sh copilot             # GitHub Copilot, current project
#   ./install.sh gemini --project    # Gemini CLI, current project
#   ./install.sh export              # files to upload/paste into ChatGPT etc.
#   ./install.sh codex --uninstall   # remove from Codex
set -euo pipefail

SRC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/skills"
SKILLS=(english-a1 english-b1 english-c1)
TOOL="claude"
SCOPE="global"
UNINSTALL=0

usage() { sed -n '2,21p' "$0" | sed 's/^# \{0,1\}//'; }

for arg in "$@"; do
  case "$arg" in
    claude|copilot|codex|gemini|export) TOOL="$arg" ;;
    --project)   SCOPE="project" ;;
    --global)    SCOPE="global-explicit" ;;
    --uninstall) UNINSTALL=1 ;;
    -h|--help)   usage; exit 0 ;;
    *) echo "Unknown option: $arg" >&2; usage; exit 1 ;;
  esac
done

# Body of a SKILL.md without its front-matter block.
body() { awk 'BEGIN{n=0} n>=2{print; next} /^---[[:space:]]*$/{n++; next}' "$1"; }
# One front-matter field (single line) of a SKILL.md.
field() { sed -n "s/^$2: *//p" "$1" | head -n1 | sed 's/^"\(.*\)"$/\1/'; }

copy_skills() { # $1 = target dir
  mkdir -p "$1"
  for s in "${SKILLS[@]}"; do
    rm -rf "${1:?}/$s"; cp -R "$SRC_DIR/$s" "$1/$s"
    echo "Installed $s -> $1/$s"
  done
}
remove_paths() { # $1 = dir, $2 = suffix
  for s in "${SKILLS[@]}"; do
    rm -rf "${1:?}/$s$2" && echo "Removed $1/$s$2"
  done
}

case "$TOOL" in
  claude)
    [[ $SCOPE == project ]] && DIR="$PWD/.claude/skills" || DIR="$HOME/.claude/skills"
    if [[ $UNINSTALL -eq 1 ]]; then remove_paths "$DIR" ""; exit 0; fi
    copy_skills "$DIR"
    echo; echo "Done. Restart Claude Code, then try:  /english-a1 SpaceX" ;;

  copilot)
    if [[ $SCOPE == global-explicit ]]; then
      DIR="$HOME/.copilot/skills"
      if [[ $UNINSTALL -eq 1 ]]; then remove_paths "$DIR" ""; exit 0; fi
      copy_skills "$DIR"
      echo; echo "Done. In Copilot CLI, ask: talk about SpaceX in basic English"; exit 0
    fi
    SK="$PWD/.github/skills"; PR="$PWD/.github/prompts"
    if [[ $UNINSTALL -eq 1 ]]; then remove_paths "$SK" ""; remove_paths "$PR" ".prompt.md"; exit 0; fi
    copy_skills "$SK"
    mkdir -p "$PR"
    for s in "${SKILLS[@]}"; do
      f="$SRC_DIR/$s/SKILL.md"
      { echo "---"
        echo "description: \"$(field "$f" description | sed 's/"/\\"/g')\""
        echo "---"
        body "$f"
        echo
        echo "The topic, news, link or text is what the user typed after the /$s command."
      } > "$PR/$s.prompt.md"
      echo "Installed prompt -> $PR/$s.prompt.md"
    done
    echo; echo "Done. In Copilot Chat (VS Code), type:  /english-a1 SpaceX" ;;

  codex)
    DIR="$HOME/.codex/skills"
    if [[ $UNINSTALL -eq 1 ]]; then remove_paths "$DIR" ""; exit 0; fi
    copy_skills "$DIR"
    echo; echo "Done. Restart Codex, then ask: talk about SpaceX in basic English" ;;

  gemini)
    [[ $SCOPE == project ]] && DIR="$PWD/.gemini/commands" || DIR="$HOME/.gemini/commands"
    if [[ $UNINSTALL -eq 1 ]]; then remove_paths "$DIR" ".toml"; exit 0; fi
    mkdir -p "$DIR"
    for s in "${SKILLS[@]}"; do
      f="$SRC_DIR/$s/SKILL.md"
      { echo "description = \"$(field "$f" description | sed 's/\\/\\\\/g; s/"/\\"/g')\""
        echo "prompt = '''"
        body "$f"
        echo
        echo "The topic, news, link or text from the user: {{args}}"
        echo "'''"
      } > "$DIR/$s.toml"
      echo "Installed command -> $DIR/$s.toml"
    done
    echo; echo "Done. In Gemini CLI, type:  /english-a1 SpaceX" ;;

  export)
    DIR="$PWD/english-skill-prompts"
    if [[ $UNINSTALL -eq 1 ]]; then rm -rf "$DIR" && echo "Removed $DIR"; exit 0; fi
    mkdir -p "$DIR"
    for s in "${SKILLS[@]}"; do
      body "$SRC_DIR/$s/SKILL.md" > "$DIR/$s.md"
      echo "Exported -> $DIR/$s.md"
    done
    echo; echo "Done. Upload or paste one of these files into ChatGPT, Gemini, Copilot or any chat." ;;
esac
