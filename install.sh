#!/usr/bin/env bash
# english-skill installer (Linux / macOS).
# Installs the skills english-a1, english-b1, english-c1 for your AI assistants.
#
# One-line install (all tools):
#   curl -o- https://raw.githubusercontent.com/jamacio/english-skill/main/install.sh | bash
#   wget -qO- https://raw.githubusercontent.com/jamacio/english-skill/main/install.sh | bash
# One tool only:
#   curl -o- https://raw.githubusercontent.com/jamacio/english-skill/main/install.sh | bash -s -- copilot
# From a clone:
#   ./install.sh [TOOL] [--project] [--uninstall]
set -euo pipefail

REPO="jamacio/english-skill"
REF="${ENGLISH_SKILL_REF:-main}"
RAW="https://raw.githubusercontent.com/$REPO/$REF"
SKILLS=(english-a1 english-b1 english-c1)
ALL_TOOLS=(claude copilot codex gemini export)
TOOL="all"
SCOPE="global"
UNINSTALL=0

usage() {
  cat <<'EOF'
english-skill installer (Linux / macOS)

Usage: install.sh [TOOL] [--project] [--uninstall]

TOOL (default: all):
  claude    Claude Code                     ~/.claude/skills       --project: ./.claude/skills
  copilot   GitHub Copilot (VS Code + CLI)  ~/.copilot/skills      --project: ./.github/skills
  codex     OpenAI Codex                    ~/.agents/skills
  gemini    Gemini CLI commands             ~/.gemini/commands     --project: ./.gemini/commands
  export    Files for ChatGPT, Gemini web or any chat: ~/english-skill-prompts
  all       All of the above (global only)

Examples:
  install.sh                     # every tool, all projects
  install.sh copilot             # GitHub Copilot only
  install.sh copilot --project   # only the project in the current folder
  install.sh --uninstall         # remove from every tool
EOF
}

for arg in "$@"; do
  case "$arg" in
    claude|copilot|codex|gemini|export|all) TOOL="$arg" ;;
    --project)   SCOPE="project" ;;
    --global)    SCOPE="global" ;;
    --uninstall) UNINSTALL=1 ;;
    -h|--help)   usage; exit 0 ;;
    *) echo "Unknown option: $arg" >&2; usage; exit 1 ;;
  esac
done

if [[ $TOOL == all && $SCOPE == project ]]; then
  echo "--project needs a tool: claude, copilot or gemini (e.g. install.sh copilot --project)." >&2
  exit 1
fi

# ---------------------------------------------------------------------------
# Where the skill files come from: the local clone, or a download from GitHub.
# ---------------------------------------------------------------------------
REPO_DIR=""
if [[ -n "${BASH_SOURCE[0]:-}" && -f "${BASH_SOURCE[0]}" ]]; then
  REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
fi

if [[ -n "$REPO_DIR" && -d "$REPO_DIR/skills" ]]; then
  SRC_DIR="$REPO_DIR/skills"
elif [[ $UNINSTALL -eq 0 ]]; then
  SRC_DIR="$(mktemp -d)"
  trap 'rm -rf "$SRC_DIR"' EXIT
  echo "Downloading english-skill ($REF) from GitHub..."
  for s in "${SKILLS[@]}"; do
    mkdir -p "$SRC_DIR/$s"
    url="$RAW/skills/$s/SKILL.md"
    if command -v curl >/dev/null 2>&1; then
      curl -fsSL "$url" -o "$SRC_DIR/$s/SKILL.md"
    elif command -v wget >/dev/null 2>&1; then
      wget -qO "$SRC_DIR/$s/SKILL.md" "$url"
    else
      echo "Please install curl or wget." >&2; exit 1
    fi
  done
  echo
fi

# A --project install writes into the current folder: never into this repository itself.
if [[ $UNINSTALL -eq 0 && $SCOPE == project && -n "$REPO_DIR" && "$PWD" == "$REPO_DIR" ]]; then
  echo "This command writes files into the current folder, and you are inside the english-skill repository." >&2
  echo "Go to the project where you want the skills, then run it with the full path:" >&2
  echo "  cd /path/to/your-project && $REPO_DIR/install.sh $*" >&2
  exit 1
fi

# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------
# Body of a SKILL.md without its front-matter block.
body() { awk 'BEGIN{n=0} n>=2{print; next} /^---[[:space:]]*$/{n++; next}' "$1"; }
# One front-matter field (single line) of a SKILL.md.
field() { sed -n "s/^$2: *//p" "$1" | head -n1 | sed 's/^"\(.*\)"$/\1/'; }

copy_skills() { # $1 = target dir
  mkdir -p "$1"
  for s in "${SKILLS[@]}"; do
    rm -rf "${1:?}/$s"; cp -R "$SRC_DIR/$s" "$1/$s"
    echo "  installed $1/$s"
  done
}
remove_paths() { # $1 = dir, $2 = suffix
  for s in "${SKILLS[@]}"; do
    if [[ -e "$1/$s$2" ]]; then rm -rf "${1:?}/$s$2"; echo "  removed $1/$s$2"; fi
  done
  # Remove the folder (and an empty .github / .gemini parent) if nothing else is left in it.
  rmdir "$1" 2>/dev/null && rmdir "$(dirname "$1")" 2>/dev/null || true
}

# ---------------------------------------------------------------------------
# One tool
# ---------------------------------------------------------------------------
run_tool() { # $1 = tool
  case "$1" in
    claude)
      echo "Claude Code"
      [[ $SCOPE == project ]] && DIR="$PWD/.claude/skills" || DIR="$HOME/.claude/skills"
      if [[ $UNINSTALL -eq 1 ]]; then remove_paths "$DIR" ""; return; fi
      copy_skills "$DIR"
      echo "  → restart Claude Code, then type: /english-a1 SpaceX" ;;

    copilot)
      echo "GitHub Copilot"
      [[ $SCOPE == project ]] && DIR="$PWD/.github/skills" || DIR="$HOME/.copilot/skills"
      if [[ $UNINSTALL -eq 1 ]]; then
        remove_paths "$DIR" ""
        # Prompt files created by older versions of this script.
        if [[ $SCOPE == project ]]; then remove_paths "$PWD/.github/prompts" ".prompt.md"; fi
        return
      fi
      copy_skills "$DIR"
      echo "  → restart VS Code, then in Copilot Chat type: /english-a1 SpaceX" ;;

    codex)
      echo "OpenAI Codex"
      if [[ $SCOPE == project ]]; then echo "  only the global install is supported" >&2; exit 1; fi
      DIR="$HOME/.agents/skills"
      if [[ $UNINSTALL -eq 1 ]]; then
        remove_paths "$DIR" ""
        remove_paths "$HOME/.codex/skills" ""   # older Codex location
        return
      fi
      copy_skills "$DIR"
      echo "  → restart Codex, then ask: talk about SpaceX in basic English" ;;

    gemini)
      echo "Gemini CLI"
      [[ $SCOPE == project ]] && DIR="$PWD/.gemini/commands" || DIR="$HOME/.gemini/commands"
      if [[ $UNINSTALL -eq 1 ]]; then remove_paths "$DIR" ".toml"; return; fi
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
        echo "  installed $DIR/$s.toml"
      done
      echo "  → in Gemini CLI type: /english-a1 SpaceX" ;;

    export)
      echo "Files for ChatGPT / Gemini web / any chat"
      DIR="$HOME/english-skill-prompts"
      if [[ $UNINSTALL -eq 1 ]]; then
        if [[ -d "$DIR" ]]; then rm -rf "$DIR"; echo "  removed $DIR"; fi
        return
      fi
      mkdir -p "$DIR"
      for s in "${SKILLS[@]}"; do
        body "$SRC_DIR/$s/SKILL.md" > "$DIR/$s.md"
        echo "  exported $DIR/$s.md"
      done
      echo "  → upload or paste one of these files into ChatGPT, Gemini or any chat" ;;
  esac
}

if [[ $TOOL == all ]]; then TOOLS=("${ALL_TOOLS[@]}"); else TOOLS=("$TOOL"); fi
for t in "${TOOLS[@]}"; do run_tool "$t"; echo; done

if [[ $UNINSTALL -eq 1 ]]; then echo "english-skill removed."; else echo "english-skill installed."; fi
