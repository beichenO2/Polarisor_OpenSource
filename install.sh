#!/usr/bin/env bash
set -euo pipefail

# Polarisor Ecosystem Installer
# Usage:
#   ./install.sh                  — Interactive skill selection
#   ./install.sh <skill-name>    — Install specific skill (ai-agent, ide-copilot, info-digest, etc.)
#   ./install.sh full            — Install everything

GITHUB_ORG="beichenO2"
INSTALL_DIR="${POLARISOR_HOME:-$(pwd)/polarisor}"
SKILLS_FILE="$(dirname "$0")/skills.json"

RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m'

print_banner() {
  echo -e "${CYAN}${BOLD}"
  echo "  ╔═══════════════════════════════════════╗"
  echo "  ║        Polarisor Ecosystem            ║"
  echo "  ║   AI-native Personal Infrastructure   ║"
  echo "  ╚═══════════════════════════════════════╝"
  echo -e "${NC}"
}

check_deps() {
  for cmd in git jq node npm; do
    if ! command -v "$cmd" &>/dev/null; then
      echo -e "${RED}Error: '$cmd' is required but not installed.${NC}"
      exit 1
    fi
  done
}

list_skills() {
  echo -e "\n${BOLD}Available Skills:${NC}\n"
  jq -r '.skills[] | "  \(.name)\t— \(.label): \(.description)"' "$SKILLS_FILE" | column -t -s $'\t'
  echo ""
}

get_repos_for_skill() {
  local skill_name="$1"
  local repos

  if [[ "$skill_name" == "full" ]]; then
    repos=$(jq -r '[.skills[].repos[]] | unique | .[] | select(. != "ALL")' "$SKILLS_FILE")
  else
    repos=$(jq -r --arg s "$skill_name" '
      .skills[] | select(.name == $s) |
      .repos[], (.deps[]? as $dep | .skills[]? // empty | select(.name == $dep) | .repos[])
    ' "$SKILLS_FILE" 2>/dev/null)

    # Resolve deps
    local deps
    deps=$(jq -r --arg s "$skill_name" '.skills[] | select(.name == $s) | .deps[]?' "$SKILLS_FILE")
    for dep in $deps; do
      local dep_repos
      dep_repos=$(jq -r --arg s "$dep" '.skills[] | select(.name == $s) | .repos[]' "$SKILLS_FILE")
      repos=$(echo -e "$repos\n$dep_repos")
    done
  fi

  echo "$repos" | sort -u | grep -v '^$'
}

clone_repo() {
  local repo="$1"
  local target="$INSTALL_DIR/$repo"

  if [[ -d "$target" ]]; then
    echo -e "  ${GREEN}✓${NC} $repo (already exists)"
    return 0
  fi

  echo -e "  ${BLUE}↓${NC} Cloning $repo..."
  if git clone --depth 1 "https://github.com/$GITHUB_ORG/$repo.git" "$target" 2>/dev/null; then
    echo -e "  ${GREEN}✓${NC} $repo"
  else
    echo -e "  ${RED}✗${NC} $repo (clone failed — repo may be private or not exist)"
    return 1
  fi
}

setup_repo() {
  local repo="$1"
  local target="$INSTALL_DIR/$repo"

  if [[ -f "$target/package.json" ]]; then
    echo -e "  ${BLUE}⚙${NC} Installing dependencies for $repo..."
    (cd "$target" && npm install --silent 2>/dev/null) || true
  fi

  if [[ -f "$target/requirements.txt" ]]; then
    echo -e "  ${BLUE}⚙${NC} Installing Python deps for $repo..."
    (cd "$target" && pip install -r requirements.txt -q 2>/dev/null) || true
  fi
}

install_skill() {
  local skill_name="$1"
  local repos

  repos=$(get_repos_for_skill "$skill_name")
  if [[ -z "$repos" ]]; then
    echo -e "${RED}Unknown skill: $skill_name${NC}"
    list_skills
    exit 1
  fi

  local label
  label=$(jq -r --arg s "$skill_name" '.skills[] | select(.name == $s) | .label' "$SKILLS_FILE")
  echo -e "\n${BOLD}Installing: ${CYAN}$label${NC}\n"
  echo -e "Target directory: ${INSTALL_DIR}\n"

  mkdir -p "$INSTALL_DIR"

  local failed=0
  while IFS= read -r repo; do
    clone_repo "$repo" || ((failed++))
  done <<< "$repos"

  if [[ $failed -gt 0 ]]; then
    echo -e "\n${RED}Warning: $failed repo(s) failed to clone.${NC}"
    echo -e "Some repos may still be private. Check https://github.com/$GITHUB_ORG\n"
  fi

  echo -e "\n${BOLD}Setting up...${NC}\n"
  while IFS= read -r repo; do
    [[ -d "$INSTALL_DIR/$repo" ]] && setup_repo "$repo"
  done <<< "$repos"

  echo -e "\n${GREEN}${BOLD}✓ Installation complete!${NC}"
  echo -e "  Location: $INSTALL_DIR"
  echo -e "  Skill: $label"
  echo -e "\nSee each project's README.md for usage instructions.\n"
}

interactive_select() {
  list_skills
  echo -e "${BOLD}Enter skill name to install (or 'full' for everything):${NC}"
  read -rp "> " choice
  if [[ -n "$choice" ]]; then
    install_skill "$choice"
  fi
}

# Main
print_banner
check_deps

if [[ $# -ge 1 ]]; then
  install_skill "$1"
else
  interactive_select
fi
