#!/bin/bash
# Sets up a Mac from this repo. Safe to run again.
set -euo pipefail

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
brew=/opt/homebrew/bin/brew
step() { printf '\n==> %s\n' "$*"; }

[[ "$(uname -sm)" == "Darwin arm64" ]] || { echo "This setup is for Apple Silicon Macs." >&2; exit 1; }

if [[ ! -x $brew ]]; then
  step "Installing Homebrew"
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi
eval "$($brew shellenv bash)"

step "Installing packages"
# One failed package shouldn't stop the rest of the setup.
bundle_ok=1
brew bundle --file="$repo/Brewfile" || bundle_ok=0

# zsh refuses completions from group-writable directories.
chmod go-w "$HOMEBREW_PREFIX/share"

# First run only: keep whatever was there before chezmoi takes over.
if [[ ! -e "$HOME/.config/chezmoi/chezmoi.toml" ]]; then
  backup="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
  for f in .zshenv .zshrc .gitconfig .tmux.conf .config/mise/config.toml; do
    if [[ -e "$HOME/$f" ]]; then
      mkdir -p "$backup/$(dirname "$f")"
      cp -p "$HOME/$f" "$backup/$f"
      echo "Backed up ~/$f to $backup"
    fi
  done
fi

step "Applying dotfiles"
chezmoi init --apply --source="$repo"

step "Installing tflint"
mise install --cd "$HOME"

# Only when no Terraform version is installed yet, so a chosen default is kept.
if ! tfenv list >/dev/null 2>&1; then
  step "Installing Terraform"
  tfenv install latest
  tfenv use latest
fi

git -C "$repo" config core.hooksPath .githooks

if (( ! bundle_ok )); then
  echo "Some packages failed (see above). Fix them and run ./install.sh again." >&2
  exit 1
fi
step "Done. Open a new terminal, then follow 'After installing' in README.md."
