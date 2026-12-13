# Everything here is installed by ./install.sh (or: brew bundle --file=Brewfile)
# tflint is not in Homebrew: mise installs it (home/dot_config/mise/config.toml).

# --- Dotfiles and shell ---
brew "chezmoi"
brew "powerlevel10k"
brew "zsh-autosuggestions"
brew "zsh-completions"
brew "zsh-syntax-highlighting"
brew "tmux"
cask "font-meslo-lg-nerd-font"

# --- Everyday CLI ---
brew "bat"
brew "btop"
brew "direnv"
brew "eza"
brew "fd"
brew "fzf"
brew "jq"
brew "mise"
brew "ripgrep"
brew "uv" # Python tools, each in its own environment
brew "tlrc" # provides `tldr`
brew "watch"
brew "yq"
brew "zoxide"

# --- Git ---
brew "gh"
brew "git-delta"
brew "gitleaks"
brew "lazygit"
brew "shellcheck"

# --- Kubernetes ---
brew "helm"
brew "eksctl"
brew "k9s"
brew "kubectx" # also provides `kubens`
brew "kubernetes-cli"
brew "kustomize"
brew "stern"

# --- Terraform ---
brew "terragrunt"
brew "tfenv" # provides `terraform`; picks the version from .terraform-version

# --- Cloud ---
brew "awscli"
cask "azure-cli"
cask "gcloud-cli"
cask "session-manager-plugin" # aws ssm start-session; its installer asks for your password

# --- Containers ---
brew "colima" # the Linux VM that runs Docker: `colima start`
brew "dive"
brew "docker" # the command-line client only
brew "docker-buildx"
brew "docker-compose"

# --- Security scanning and CI ---
brew "act" # run GitHub Actions locally; needs Docker
brew "grype"
brew "trivy"

# --- Network ---
brew "doggo"
brew "httpie"
brew "mtr"
brew "nmap"

# Skipped when iTerm2 was already installed by hand, to avoid a second copy.
cask "iterm2" unless ["/Applications", "#{Dir.home}/Applications"].any? { |d| File.exist?("#{d}/iTerm.app") }
