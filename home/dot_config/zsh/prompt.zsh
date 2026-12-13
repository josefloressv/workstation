# Powerlevel10k: its stock "lean" preset plus the overrides below.
# If you run `p10k configure`, the resulting ~/.p10k.zsh replaces the preset.
() {
  local p10k="$HOMEBREW_PREFIX/share/powerlevel10k"
  [[ -r "$p10k/powerlevel10k.zsh-theme" ]] || return
  source "$p10k/powerlevel10k.zsh-theme"
  if [[ -r "$HOME/.p10k.zsh" ]]; then
    source "$HOME/.p10k.zsh"
  else
    source "$p10k/config/p10k-lean.zsh"
  fi

  # Quiet, because direnv may print while the first prompt loads.
  typeset -g POWERLEVEL9K_INSTANT_PROMPT=quiet

  # Always show where commands will land, not only while typing them.
  unset POWERLEVEL9K_AWS_SHOW_ON_COMMAND POWERLEVEL9K_KUBECONTEXT_SHOW_ON_COMMAND

  # Production is white on red. (#i) ignores case, so "Production" counts too;
  # the first pattern keeps "nonprod" from matching.
  setopt local_options extended_glob
  local nonprod='(#i)*non(|-|_)prod*' prod='(#i)*prod*'
  typeset -g POWERLEVEL9K_AWS_CLASSES=("$nonprod" DEFAULT "$prod" PROD '*' DEFAULT)
  typeset -g POWERLEVEL9K_AWS_PROD_FOREGROUND=255
  typeset -g POWERLEVEL9K_AWS_PROD_BACKGROUND=160
  typeset -g POWERLEVEL9K_AWS_DEFAULT_FOREGROUND=208
  typeset -g POWERLEVEL9K_KUBECONTEXT_CLASSES=("$nonprod" DEFAULT "$prod" PROD '*' DEFAULT)
  typeset -g POWERLEVEL9K_KUBECONTEXT_PROD_FOREGROUND=255
  typeset -g POWERLEVEL9K_KUBECONTEXT_PROD_BACKGROUND=160
  typeset -g POWERLEVEL9K_KUBECONTEXT_DEFAULT_FOREGROUND=134

  (( ! $+functions[p10k] )) || p10k reload
}
