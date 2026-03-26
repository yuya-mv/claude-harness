#!/usr/bin/env bash
# Claude Code Harness - Setup Script
# Works on macOS, Linux, and Windows (Git Bash / MSYS2)
#
# Usage:
#   ./setup.sh              # Install to ~/.claude/
#   ./setup.sh --dry-run    # Preview changes without installing
#   ./setup.sh --force      # Overwrite existing settings.json

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CLAUDE_DIR="$HOME/.claude"
DRY_RUN=false
FORCE=false

# Parse arguments
for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY_RUN=true ;;
    --force)   FORCE=true ;;
    --help|-h)
      echo "Usage: ./setup.sh [--dry-run] [--force]"
      echo ""
      echo "  --dry-run  Preview changes without installing"
      echo "  --force    Overwrite existing settings.json"
      exit 0
      ;;
    *)
      echo "Unknown argument: $arg"
      exit 1
      ;;
  esac
done

info()  { echo "[INFO]  $*"; }
warn()  { echo "[WARN]  $*"; }
ok()    { echo "[OK]    $*"; }
skip()  { echo "[SKIP]  $*"; }

# Create directory if it doesn't exist
ensure_dir() {
  local dir="$1"
  if [ ! -d "$dir" ]; then
    if $DRY_RUN; then
      info "Would create directory: $dir"
    else
      mkdir -p "$dir"
      ok "Created directory: $dir"
    fi
  fi
}

# Copy file with optional overwrite protection
copy_file() {
  local src="$1"
  local dest="$2"
  local overwrite="${3:-true}"

  if [ ! -f "$src" ]; then
    warn "Source not found: $src"
    return
  fi

  if [ -f "$dest" ] && [ "$overwrite" = "false" ]; then
    skip "Already exists (not overwriting): $dest"
    return
  fi

  if $DRY_RUN; then
    if [ -f "$dest" ]; then
      info "Would overwrite: $dest"
    else
      info "Would copy: $src -> $dest"
    fi
  else
    cp "$src" "$dest"
    ok "Installed: $dest"
  fi
}

# Copy directory recursively
copy_dir() {
  local src="$1"
  local dest="$2"

  if [ ! -d "$src" ]; then
    warn "Source directory not found: $src"
    return
  fi

  ensure_dir "$dest"

  find "$src" -type f | while read -r file; do
    local rel="${file#$src/}"
    local dest_file="$dest/$rel"
    ensure_dir "$(dirname "$dest_file")"
    copy_file "$file" "$dest_file" "true"
  done
}

echo "========================================="
echo "  Claude Code Harness Setup"
echo "========================================="
echo ""
if $DRY_RUN; then
  echo "  Mode: DRY RUN (no changes will be made)"
  echo ""
fi
echo "  Source:      $SCRIPT_DIR"
echo "  Destination: $CLAUDE_DIR"
echo ""

# Step 1: Ensure base directories
info "Step 1: Creating directories..."
ensure_dir "$CLAUDE_DIR"
ensure_dir "$CLAUDE_DIR/scripts/hooks"
ensure_dir "$CLAUDE_DIR/scripts/lib"
ensure_dir "$CLAUDE_DIR/commands"
ensure_dir "$CLAUDE_DIR/sessions"
ensure_dir "$CLAUDE_DIR/session-data"
ensure_dir "$CLAUDE_DIR/skills/learned"
echo ""

# Step 2: Copy scripts (hooks + lib)
info "Step 2: Installing scripts..."
copy_dir "$SCRIPT_DIR/scripts" "$CLAUDE_DIR/scripts"
echo ""

# Step 3: Copy commands
info "Step 3: Installing commands..."
copy_dir "$SCRIPT_DIR/commands" "$CLAUDE_DIR/commands"
echo ""

# Step 4: Install settings.json (don't overwrite unless --force)
info "Step 4: Installing settings..."
if $FORCE; then
  copy_file "$SCRIPT_DIR/settings.template.json" "$CLAUDE_DIR/settings.json" "true"
else
  copy_file "$SCRIPT_DIR/settings.template.json" "$CLAUDE_DIR/settings.json" "false"
fi
echo ""

# Step 5: Verify
info "Step 5: Verification..."
if ! $DRY_RUN; then
  # Check Node.js availability
  if command -v node &>/dev/null; then
    ok "Node.js found: $(node --version)"
  else
    warn "Node.js not found - hooks require Node.js to run"
  fi

  # Verify key files exist
  for f in \
    "$CLAUDE_DIR/scripts/hooks/session-start.js" \
    "$CLAUDE_DIR/scripts/hooks/session-end.js" \
    "$CLAUDE_DIR/scripts/lib/utils.js" \
    "$CLAUDE_DIR/scripts/lib/session-manager.js" \
    "$CLAUDE_DIR/scripts/lib/session-aliases.js" \
    "$CLAUDE_DIR/settings.json"; do
    if [ -f "$f" ]; then
      ok "Verified: $f"
    else
      warn "Missing: $f"
    fi
  done
fi

echo ""
echo "========================================="
if $DRY_RUN; then
  echo "  Dry run complete. No changes made."
else
  echo "  Setup complete!"
fi
echo "========================================="
echo ""
echo "Next steps:"
echo "  1. Open a new Claude Code session to verify hooks work"
echo "  2. Add project-specific permissions to ~/.claude/settings.json as needed"
echo "  3. Install plugins: claude plugins install company@cc-company"
echo ""
