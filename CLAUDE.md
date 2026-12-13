# CLAUDE.md

Public workstation setup for an Apple Silicon Mac: `Brewfile` for tools, chezmoi for dotfiles, `install.sh` to run both. `bootstrap.sh` clones the repo on a new Mac.

## Layout

- `.chezmoiroot` makes `home/` the chezmoi source. Files outside it are never copied to `~`.
- `home/dot_zshrc` loads `~/.config/zsh/aliases.zsh` and `prompt.zsh`.
- `home/.chezmoiexternal.toml` downloads Oh My Zsh. zsh plugins and Powerlevel10k come from Homebrew.
- `home/private_Library/.../dotfiles.json` is an iTerm2 dynamic profile. Edit it here, not in iTerm2's settings.
- `home/dot_zshenv` holds the `assume` alias (Granted). `.zshrc` loads `~/.chepy/chepy.sh` if present; that tool, Granted and aws-sso-util are installed from a separate private repo, not here.
- `home/private_dot_claude/` has the Claude Code status line. `modify_private_settings.json` sets one key and keeps the rest, because Claude Code writes to that file.
- `home/private_dot_docker/` only links the compose and buildx plugins. Docker owns `config.json`.
- `setup/security.sh` is for Linux. On the Mac those tools come from `Brewfile`.

## Rules

- **The repo is public.** Never commit credentials, AWS account IDs, SSO URLs, profile names, internal hostnames, cluster names, email addresses or anything from an employer. Those go in `~/.zshrc.local` or `~/.gitconfig.local`. gitleaks does not catch most of them, so check the diff.
- Edit files under `home/`, not the copies in `~`, then run `chezmoi apply`.
- Terraform is managed by `tfenv`. Do not add it to `Brewfile` or mise.
- Production warnings (prompt and status line) must ignore case and must not match `nonprod`.
- Do not alias over standard commands (`ls`, `cat`, `grep`, `find`).
- tmux keeps the default `Ctrl-b` prefix.
- `install.sh` must stay safe to run again and work with the stock macOS bash 3.2.

## Order in `.zshrc`

The terminal check first, then instant prompt (which redirects stdin and stdout, so `-t` tests after it are wrong); completions on `fpath` before Oh My Zsh; zsh-syntax-highlighting last.

## Checks

```sh
shellcheck install.sh bootstrap.sh .githooks/pre-commit home/private_dot_claude/*
zsh -n home/dot_zshrc home/dot_config/zsh/*.zsh
chezmoi diff
zsh -lic exit </dev/null 2>&1 | cat   # should print nothing
tmux -L test -f home/dot_tmux.conf new -d && tmux -L test kill-server
gitleaks dir . --redact
```
