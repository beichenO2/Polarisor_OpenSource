#!/usr/bin/env bash
set -euo pipefail

# Polarisor Sanitization Script
# Copies a project from private workspace to public, removing sensitive content.
#
# Usage: ./sanitize.sh <project-name> [source-dir] [target-dir]
#   project-name: Name of the project (e.g., PolarClaw, digist)
#   source-dir:   Source path (default: ~/Polarisor/<project-name>)
#   target-dir:   Target path (default: ~/Desktop/opensource/<project-name>)

PROJECT="${1:?Usage: sanitize.sh <project-name>}"
SOURCE="${2:-$HOME/Polarisor/$PROJECT}"
TARGET="${3:-$HOME/Desktop/opensource/$PROJECT}"

TEMPLATE_DIR="$(dirname "$0")"

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${GREEN}Sanitizing: ${PROJECT}${NC}"
echo "  Source: $SOURCE"
echo "  Target: $TARGET"
echo ""

if [[ ! -d "$SOURCE" ]]; then
  echo -e "${RED}Error: Source directory does not exist: $SOURCE${NC}"
  exit 1
fi

# Remove old target if exists (robust against macOS .DS_Store / file flags)
if [[ -d "$TARGET" ]]; then
  echo -e "${YELLOW}Target exists, removing...${NC}"
  chflags -R nouchg,noschg,nohidden "$TARGET" 2>/dev/null || true
  chmod -R u+rwx "$TARGET" 2>/dev/null || true
  rm -rf "$TARGET" 2>/dev/null || find "$TARGET" -depth -delete 2>/dev/null || true
  [[ -d "$TARGET" ]] && { echo -e "${RED}Failed to remove $TARGET${NC}"; exit 1; }
fi

# Copy without .git, build artifacts, deps, coverage, vendored upstreams
echo "Copying source (excluding .git / deps / build / coverage / upstreams)..."
rsync -a \
  --exclude='.git' \
  --exclude='node_modules' \
  --exclude='dist' \
  --exclude='build' \
  --exclude='out' \
  --exclude='release' \
  --exclude='runs' \
  --exclude='.next' \
  --exclude='.turbo' \
  --exclude='.cache' \
  --exclude='outbox' \
  --exclude='coverage' \
  --exclude='.nyc_output' \
  --exclude='__pycache__' \
  --exclude='.pytest_cache' \
  --exclude='.ruff_cache' \
  --exclude='.mypy_cache' \
  --exclude='.cluster' \
  --exclude='.venv' \
  --exclude='venv' \
  --exclude='*-upstream' \
  --exclude='data' \
  --exclude='.archived' \
  --exclude='.clawbin' \
  --exclude='tmp' \
  --exclude='logs' \
  --exclude='.planning' \
  --exclude='.sotagent-outbox' \
  --exclude='任务书' \
  --exclude='*.sqlite' \
  --exclude='*.db' \
  --exclude='*.jsonl' \
  --exclude='results' \
  --exclude='output' \
  --exclude='eternal-optimizer' \
  --exclude='vault' \
  --exclude='vault-backup.json' \
  --exclude='screenshots' \
  --exclude='经验总结' \
  --exclude='致继任者' \
  --exclude='reference' \
  --exclude='my_requirement.md' \
  --exclude='项目字典' \
  "$SOURCE/" "$TARGET/"

# Remove sensitive directories
REMOVE_DIRS=(
  ".planning"
  ".sotagent-outbox"
  "任务书"
  "_reports"
  "data"
  "tmp"
  ".archived"
  ".clawbin"
  "node_modules"
  "__pycache__"
  ".venv"
  "knowledge/crystals"
)

echo "Removing sensitive directories..."
for dir in "${REMOVE_DIRS[@]}"; do
  if [[ -d "$TARGET/$dir" ]]; then
    rm -rf "$TARGET/$dir"
    echo -e "  ${RED}✗${NC} Removed: $dir"
  fi
done

# Remove sensitive files
echo "Removing sensitive files..."
find "$TARGET" -name ".env" -o -name ".env.*" -o -name "*.secret" \
  -o -name "*.key" -o -name "*.pem" -o -name "credentials*" \
  -o -name "tokens*" -o -name "*.sqlite" -o -name "*.db" \
  -o -name "*.jsonl" -o -name ".DS_Store" -o -name "config.local.*" \
  2>/dev/null | while read -r f; do
  rm -f "$f"
  echo -e "  ${RED}✗${NC} Removed: ${f#$TARGET/}"
done

# Scrub internal absolute user paths (privacy). Local ports/endpoints are kept
# intentionally — open-source users reuse the same local Polarisor setup.
echo "Scrubbing internal user home paths (/Users/<user> → ~)..."
SCRUB_FILES=$(grep -rlIE '/Users/[A-Za-z0-9._-]+' "$TARGET" 2>/dev/null || true)
if [[ -n "$SCRUB_FILES" ]]; then
  while IFS= read -r f; do
    sed -i '' -E 's#/Users/[A-Za-z0-9._-]+#~#g' "$f" 2>/dev/null && \
      echo -e "  ${GREEN}~${NC} scrubbed: ${f#$TARGET/}"
  done <<< "$SCRUB_FILES"
fi

# Scrub Tailscale private IPs (100.64.0.0/10 CGNAT range) — private VPN addresses,
# not service ports; must not be published.
echo "Scrubbing Tailscale private IPs (100.64.0.0/10 → <tailscale-ip>)..."
TS_FILES=$(grep -rlIE '100\.(6[4-9]|[7-9][0-9]|1[01][0-9]|12[0-7])\.[0-9]+\.[0-9]+' "$TARGET" 2>/dev/null || true)
if [[ -n "$TS_FILES" ]]; then
  while IFS= read -r f; do
    sed -i '' -E 's#100\.(6[4-9]|[7-9][0-9]|1[01][0-9]|12[0-7])\.[0-9]+\.[0-9]+#<tailscale-ip>#g' "$f" 2>/dev/null && \
      echo -e "  ${GREEN}~${NC} scrubbed TS IP: ${f#$TARGET/}"
  done <<< "$TS_FILES"
fi

# Copy .gitignore template
cp "$TEMPLATE_DIR/.gitignore-public" "$TARGET/.gitignore"
echo -e "  ${GREEN}✓${NC} Applied .gitignore-public"

# Scan for potential secrets in remaining files
echo ""
echo "Scanning for potential secrets (real keys + leftover user paths only;"
echo "  local ports/endpoints intentionally allowed)..."
SUSPECTS=$(grep -rl --include="*.ts" --include="*.js" --include="*.json" --include="*.md" \
  -E '(sk-[A-Za-z0-9]{16}|AKIA[0-9A-Z]{16}|ghp_[A-Za-z0-9]{20}|gho_[A-Za-z0-9]{20}|xoxb-[A-Za-z0-9-]{20}|/Users/[a-z])' "$TARGET" 2>/dev/null || true)

if [[ -n "$SUSPECTS" ]]; then
  echo -e "${YELLOW}⚠ Potential secrets or internal references found in:${NC}"
  echo "$SUSPECTS" | while read -r f; do
    echo -e "  ${YELLOW}!${NC} ${f#$TARGET/}"
  done
  echo -e "\n${YELLOW}Please review these files manually before publishing.${NC}"
else
  echo -e "${GREEN}✓ No obvious secrets detected.${NC}"
fi

echo ""
echo -e "${GREEN}${PROJECT} sanitized successfully at: $TARGET${NC}"
echo "Next steps:"
echo "  1. Review remaining files for internal references"
echo "  2. Write/update README.md"
echo "  3. git init && git add -A && git commit"
echo "  4. Create public repo on GitHub and push"
