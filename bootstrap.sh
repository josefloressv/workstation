#!/usr/bin/env bash
# Usage: curl -fsSL https://raw.githubusercontent.com/you/workstation/main/bootstrap.sh | bash

set -euo pipefail

REPO_DIR="$HOME/.workstation"

echo "→ Cloning workstation repo..."
git clone https://github.com/youruser/workstation "$REPO_DIR"

echo "→ Running setup..."
# bash "$REPO_DIR/setup/core.sh"
bash "$REPO_DIR/setup/security.sh"
# bash "$REPO_DIR/setup/cloud.sh"
# bash "$REPO_DIR/setup/containers.sh"
# bash "$REPO_DIR/setup/editors.sh"

echo "✓ Done. Restart your shell."