#!/usr/bin/env bash
#
# sync-opensource.sh — Re-sync a private Polarisor project to its public
# <Repo>_OpenSource mirror, preserving the mirror's git history.
#
# Flow per project:  改源 → 重新 sanitize → 安全门控 → 提交并推送镜像
#   1. Stash the mirror's existing .git (keep history)
#   2. Run sanitize.sh (rebuilds the sanitized working tree)
#   3. Gate: abort if real secrets or leftover /Users home paths appear
#      (test fixtures under tests/ are ignored)
#   4. Restore .git, commit a dated snapshot, push
#
# Usage:
#   ./sync-opensource.sh <project>     # e.g. ./sync-opensource.sh digist
#   ./sync-opensource.sh all           # sync every published mirror
#
# Notes:
#   - Source default: ~/Polarisor/<project>  (private SSoT)
#   - Mirror default: ~/Desktop/opensource/<project>  (push target)
#   - Ports/endpoints are intentionally kept; only /Users home paths are scrubbed.

set -uo pipefail

PROJECT="${1:?Usage: sync-opensource.sh <project> | all}"
TEMPLATE_DIR="$(cd "$(dirname "$0")" && pwd)"
SAN="$TEMPLATE_DIR/sanitize.sh"
OS_ROOT="${POLARISOR_OPENSOURCE:-$HOME/Desktop/opensource}"
GH_ORG="beichenO2"

GREEN='\033[0;32m'; RED='\033[0;31m'; YELLOW='\033[1;33m'; NC='\033[0m'

# Mirror repo name for a project (default <proj>_OpenSource; Clock → PolarClock_OpenSource)
mirror_name() {
  case "$1" in
    Clock) echo "PolarClock_OpenSource" ;;
    *)     echo "${1}_OpenSource" ;;
  esac
}

# Every project that has a public mirror
ALL_PROJECTS=(
  Agent_core AutoOffice Clock KnowLever PolarClaw PolarCopilot PolarDesign
  PolarOps PolarPilot PolarPort PolarPrivate PolarProcess PolarUI SOTAgent
  digist tqsdk
)

sync_one() {
  local proj="$1"
  local name; name="$(mirror_name "$proj")"
  local tgt="$OS_ROOT/$proj"
  echo -e "${GREEN}===== sync $proj → $name =====${NC}"

  # 1. preserve existing mirror history
  local gitbak=""
  if [[ -d "$tgt/.git" ]]; then
    gitbak="$(mktemp -d)"
    mv "$tgt/.git" "$gitbak/.git"
  fi

  # 2. rebuild sanitized tree
  if ! bash "$SAN" "$proj" >/tmp/sync_${proj}.log 2>&1; then
    echo -e "  ${RED}sanitize failed${NC} (see /tmp/sync_${proj}.log)"
    [[ -n "$gitbak" ]] && { mkdir -p "$tgt"; mv "$gitbak/.git" "$tgt/.git"; rmdir "$gitbak" 2>/dev/null; }
    return 1
  fi

  # 3. safety gate (real keys or leftover home paths, excluding test fixtures)
  local bad
  bad="$(grep -rIlE '(sk-[A-Za-z0-9]{16}|ghp_[A-Za-z0-9]{20}|AKIA[0-9A-Z]{16}|/Users/[A-Za-z0-9._-]+|100\.(6[4-9]|[7-9][0-9]|1[01][0-9]|12[0-7])\.[0-9]+\.[0-9]+)' "$tgt" 2>/dev/null | grep -v '/tests/' | head -3)"
  if [[ -n "$bad" ]]; then
    echo -e "  ${RED}ABORT — sensitive content detected:${NC}"
    echo "$bad" | sed "s#$tgt/#    #"
    [[ -n "$gitbak" ]] && { mv "$gitbak/.git" "$tgt/.git"; rmdir "$gitbak" 2>/dev/null; }
    return 1
  fi

  # 4. restore history (or init fresh) + commit + push
  if [[ -n "$gitbak" ]]; then
    mv "$gitbak/.git" "$tgt/.git"; rmdir "$gitbak" 2>/dev/null
  else
    ( cd "$tgt" && git init -b main -q && git remote add origin "git@github.com:$GH_ORG/$name.git" )
  fi

  ( cd "$tgt"
    git add -A
    if git diff --cached --quiet; then
      echo -e "  ${YELLOW}no changes — mirror already up to date${NC}"
    else
      git commit -q -m "sync from Polarisor source ($(date +%F))"
      if git push -q 2>/dev/null; then
        echo -e "  ${GREEN}✓ pushed${NC} $name"
      else
        git push -q -u origin main 2>/dev/null && echo -e "  ${GREEN}✓ pushed${NC} $name" || echo -e "  ${RED}push failed${NC} $name"
      fi
    fi
  )
}

if [[ "$PROJECT" == "all" ]]; then
  for p in "${ALL_PROJECTS[@]}"; do sync_one "$p"; done
else
  sync_one "$PROJECT"
fi
