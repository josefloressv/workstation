#!/bin/bash
# New Mac: curl -fsSL https://raw.githubusercontent.com/josefloressv/workstation/main/bootstrap.sh | bash
set -euo pipefail

repo="${WORKSTATION_DIR:-$HOME/git/workstation}"

if ! xcode-select -p >/dev/null 2>&1; then
  xcode-select --install || true
  echo "Finish installing the Command Line Tools in the window that opened, then run this again." >&2
  exit 1
fi

if [[ ! -d "$repo/.git" ]]; then
  mkdir -p "$(dirname "$repo")"
  git clone https://github.com/josefloressv/workstation.git "$repo"
fi

# When piped from curl, stdin is this script; installers need the real terminal.
exec "$repo/install.sh" </dev/tty
