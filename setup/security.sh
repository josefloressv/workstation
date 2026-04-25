#!/usr/bin/env bash
# setup/security.sh
# Installs security scanning tools: trivy, grype, docker scout
#
# Usage:
#   bash setup/security.sh
#   bash setup/security.sh --dry-run   # print what would be installed, no changes

set -euo pipefail

# ─────────────────────────────────────────────
# Config
# ─────────────────────────────────────────────

TRIVY_VERSION="${TRIVY_VERSION:-latest}"
GRYPE_VERSION="${GRYPE_VERSION:-latest}"
DRY_RUN=false

# ─────────────────────────────────────────────
# Helpers
# ─────────────────────────────────────────────

log()     { echo "[security] $*"; }
success() { echo "[security] ✓ $*"; }
warn()    { echo "[security] ⚠ $*" >&2; }
die()     { echo "[security] ✗ $*" >&2; exit 1; }

is_installed() { command -v "$1" &>/dev/null; }

detect_os() {
  case "$(uname -s)" in
    Darwin) echo "macos" ;;
    Linux)  echo "linux" ;;
    *)      die "Unsupported OS: $(uname -s)" ;;
  esac
}

detect_arch() {
  case "$(uname -m)" in
    x86_64)          echo "amd64" ;;
    arm64 | aarch64) echo "arm64" ;;
    *)               die "Unsupported architecture: $(uname -m)" ;;
  esac
}

run() {
  if [[ "$DRY_RUN" == true ]]; then
    echo "[dry-run] $*"
  else
    "$@"
  fi
}

# ─────────────────────────────────────────────
# Argument parsing
# ─────────────────────────────────────────────

for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY_RUN=true ;;
    *) warn "Unknown argument: $arg" ;;
  esac
done

# ─────────────────────────────────────────────
# Main
# ─────────────────────────────────────────────

OS=$(detect_os)
ARCH=$(detect_arch)

log "Platform: $OS/$ARCH"
[[ "$DRY_RUN" == true ]] && log "Dry-run mode enabled — no changes will be made"

# ─── Trivy ────────────────────────────────────

install_trivy() {
  if is_installed trivy; then
    success "trivy already installed: $(trivy --version 2>/dev/null | head -1)"
    return
  fi

  log "Installing trivy..."

  if [[ "$OS" == "macos" ]]; then
    run brew install trivy

  elif [[ "$OS" == "linux" ]]; then
    # Official install script — handles version resolution and checksum verification
    run curl -sfL https://raw.githubusercontent.com/aquasecurity/trivy/main/contrib/install.sh \
      | run sh -s -- -b /usr/local/bin ${TRIVY_VERSION}
  fi

  if [[ "$DRY_RUN" == false ]]; then
    is_installed trivy || die "trivy installation failed"
    success "trivy installed: $(trivy --version 2>/dev/null | head -1)"
  fi
}

# ─── Grype ────────────────────────────────────

install_grype() {
  if is_installed grype; then
    success "grype already installed: $(grype version 2>/dev/null | grep Version | head -1)"
    return
  fi

  log "Installing grype..."

  if [[ "$OS" == "macos" ]]; then
    run brew install grype

  elif [[ "$OS" == "linux" ]]; then
    run curl -sSfL https://raw.githubusercontent.com/anchore/grype/main/install.sh \
      | run sh -s -- -b /usr/local/bin ${GRYPE_VERSION}
  fi

  if [[ "$DRY_RUN" == false ]]; then
    is_installed grype || die "grype installation failed"
    success "grype installed: $(grype version 2>/dev/null | grep Version | head -1)"
  fi
}

# ─── Docker Scout ─────────────────────────────

install_docker_scout() {
  # Scout ships as a Docker CLI plugin
  if docker scout version &>/dev/null 2>&1; then
    success "docker scout already installed: $(docker scout version 2>/dev/null | head -1)"
    return
  fi

  if ! is_installed docker; then
    warn "docker not found — skipping docker scout installation"
    warn "Install Docker first, then re-run: bash setup/security.sh"
    return
  fi

  log "Installing docker scout plugin..."

  SCOUT_PLUGIN_DIR="${HOME}/.docker/cli-plugins"

  if [[ "$OS" == "macos" ]]; then
    run brew install docker-scout

  elif [[ "$OS" == "linux" ]]; then
    run mkdir -p "$SCOUT_PLUGIN_DIR"

    SCOUT_URL="https://github.com/docker/scout-cli/releases/latest/download/docker-scout_linux_${ARCH}.tar.gz"
    TMP_DIR=$(mktemp -d)

    run curl -fsSL "$SCOUT_URL" -o "$TMP_DIR/docker-scout.tar.gz"
    run tar -xzf "$TMP_DIR/docker-scout.tar.gz" -C "$TMP_DIR"
    run mv "$TMP_DIR/docker-scout" "$SCOUT_PLUGIN_DIR/docker-scout"
    run chmod +x "$SCOUT_PLUGIN_DIR/docker-scout"
    run rm -rf "$TMP_DIR"
  fi

  if [[ "$DRY_RUN" == false ]]; then
    docker scout version &>/dev/null || warn "docker scout installed but could not verify — try: docker scout version"
    success "docker scout installed"
  fi
}

# ─── Verify all ───────────────────────────────

verify_all() {
  [[ "$DRY_RUN" == true ]] && return

  log "Verifying installations..."
  local failed=0

  for tool in trivy grype; do
    if is_installed "$tool"; then
      success "$tool: OK"
    else
      warn "$tool: NOT FOUND"
      ((failed++)) || true
    fi
  done

  if docker scout version &>/dev/null 2>&1; then
    success "docker scout: OK"
  else
    warn "docker scout: NOT FOUND (requires Docker)"
  fi

  if [[ $failed -gt 0 ]]; then
    die "$failed tool(s) failed to install. Check output above."
  fi
}

# ─────────────────────────────────────────────
# Run
# ─────────────────────────────────────────────

install_trivy
install_grype
install_docker_scout
verify_all

log "Done. Run 'trivy image --help' or 'grype --help' to get started."
log "See docs/security-scanning.md for usage examples and workflows."