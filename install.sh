#!/usr/bin/env bash
# Install the english-skill skills (english-a1, english-b1, english-c1) into an AI assistant.
# By default everything is installed GLOBALLY (your home folder): the skills work in every project.
#
# Usage:
#   ./install.sh [TOOL] [--project] [--uninstall]
#
# TOOL (global location / with --project: current folder):
#   claude   (default) Claude Code          ~/.claude/skills       ./.claude/skills
#   copilot  GitHub Copilot (VS Code + CLI)  ~/.copilot/skills      ./.github/skills
#   codex    OpenAI Codex                    ~/.agents/skills       -
#   gemini   Gemini CLI commands             ~/.gemini/commands     ./.gemini/commands
#   export   Files for ChatGPT, Gemini web or any chat: ~/english-skill-prompts
#
# Examples:
#   ./install.sh                   # Claude Code, all projects
#   ./install.sh copilot           # GitHub Copilot, all projects
#   ./install.sh gemini            # Gemini CLI, all projects
#   ./install.sh export            # files to upload/paste into ChatGPT etc.
#   ./install.sh copilot --project # only the project in the current folder
#   ./install.sh codex --uninstall # remove from Codex
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC_DIR="$REPO_DIR/skills"
SKILLS=(english-a1 english-b1 english-c1)
TOOL="claude"
SCOPE="global"
UNINSTALL=0

usage() { sed -n '2,21p' "$0" | sed 's/^# \{0,1\}//'; }

for arg in "$@"; do
  case "$arg" in
    claude|copilot|codex|gemini|export) TOOL="$arg" ;;
    --project)   SCOPE="project" ;;
    --global)    SCOPE="global" ;;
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
  # Remove the folder (and an empty .github / .gemini parent) if nothing else is left in it.
  rmdir "$1" 2>/dev/null && rmdir "$(dirname "$1")" 2>/dev/null || true
}

# A --project install writes into the current folder: never into this repository itself.
if [[ $UNINSTALL -eq 0 && $SCOPE == project && "$PWD" == "$REPO_DIR" ]]; then
  echo "This command writes files into the current folder, and you are inside the english-skill repository." >&2
  echo "Go to the project where you want the skills, then run it with the full path:" >&2
  echo "  cd /path/to/your-project && $REPO_DIR/install.sh $*" >&2
  exit 1
fi

case "$TOOL" in
  claude)
    [[ $SCOPE == project ]] && DIR="$PWD/.claude/skills" || DIR="$HOME/.claude/skills"
    if [[ $UNINSTALL -eq 1 ]]; then remove_paths "$DIR" ""; exit 0; fi
    copy_skills "$DIR"
    echo; echo "Done. Restart Claude Code, then try:  /english-a1 SpaceX" ;;

  copilot)
    [[ $SCOPE == project ]] && DIR="$PWD/.github/skills" || DIR="$HOME/.copilot/skills"
    if [[ $UNINSTALL -eq 1 ]]; then
      remove_paths "$DIR" ""
      # Prompt files created by older versions of this script.
      [[ $SCOPE == project ]] && remove_paths "$PWD/.github/prompts" ".prompt.md" >/dev/null
      exit 0
    fi
    copy_skills "$DIR"
    echo; echo "Done. Restart VS Code, then in Copilot Chat type:  /english-a1 SpaceX" ;;

  codex)
    if [[ $SCOPE == project ]]; then echo "Codex: only the global install is supported." >&2; exit 1; fi
    DIR="$HOME/.agents/skills"
    if [[ $UNINSTALL -eq 1 ]]; then
      remove_paths "$DIR" ""
      remove_paths "$HOME/.codex/skills" "" >/dev/null   # older Codex location
      exit 0
    fi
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
    DIR="$HOME/english-skill-prompts"
    if [[ $UNINSTALL -eq 1 ]]; then rm -rf "$DIR" && echo "Removed $DIR"; exit 0; fi
    mkdir -p "$DIR"
    for s in "${SKILLS[@]}"; do
      body "$SRC_DIR/$s/SKILL.md" > "$DIR/$s.md"
      echo "Exported -> $DIR/$s.md"
    done
    echo; echo "Done. Upload or paste one of these files into ChatGPT, Gemini, Copilot or any chat." ;;
esac
