# `ls`, `cat`, `grep` and `find` are left alone on purpose: the modern tools
# take different flags (`ls -ltr` breaks under eza), and servers don't have them.

# --- Files ---
alias l='eza --icons=auto --group-directories-first'
alias ll='eza -l --git --icons=auto --group-directories-first'
alias la='eza -la --git --icons=auto --group-directories-first'
alias lt='eza --tree --level=2 --icons=auto'

# --- Kubernetes (Oh My Zsh's kubectl plugin adds k, kgp, kl, kaf, ...) ---
alias kctx='kubectx'
alias kns='kubens'

# --- AWS (Oh My Zsh's aws plugin adds `asp <profile>` to switch profile) ---
alias awho='aws sts get-caller-identity'
alias alogin='aws sso login'

# Open a shell on an EC2 instance: assm i-0123456789abcdef0
assm() {
  [[ -n "$1" ]] || { print -u2 'usage: assm <instance-id> [aws options]'; return 1; }
  aws ssm start-session --target "$@"
}

# --- Git ---
alias lg='lazygit'

# --- Claude Code ---
# Claude Code with the work subscription. Its login, settings and history live in
# ~/.claude-work, apart from the personal ones in ~/.claude.
claudio() { CLAUDE_CONFIG_DIR="$HOME/.claude-work" claude "$@"; }

# --- tmux ---
# Attach to a session, creating it if needed: t [name]
t() {
  local name="${1:-main}"
  if [[ -n "$TMUX" ]]; then
    tmux has-session -t "=$name" 2>/dev/null || tmux new-session -d -s "$name"
    tmux switch-client -t "=$name"
  else
    tmux new-session -A -s "$name"
  fi
}

# --- Network ---
alias myip='curl -fsS https://checkip.amazonaws.com'
alias ports='lsof -nP -iTCP -sTCP:LISTEN'
