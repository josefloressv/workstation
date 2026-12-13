# workstation

> Workstation-as-code: the tools, configs and dotfiles I use every day as an SRE.

Built for Apple Silicon Macs: iTerm2, zsh with Oh My Zsh and Powerlevel10k, tmux, Claude Code, and tools for AWS, Azure, GCP, Kubernetes, Terraform and containers. See the [`Brewfile`](Brewfile) for the full list.

## Install

On a new Mac:

```sh
curl -fsSL https://raw.githubusercontent.com/josefloressv/workstation/main/bootstrap.sh | bash
```

Or from a clone:

```sh
git clone https://github.com/josefloressv/workstation.git ~/git/workstation
~/git/workstation/install.sh
```

Both can be run again at any time. The first run copies any existing shell, git, tmux or mise config it replaces to `~/.dotfiles-backup/`.

To update a Mac that is already set up: `git pull && ./install.sh`.

## After installing

1. **iTerm2 profile:** Settings > Profiles > **SRE** > Other Actions > **Set as Default**, then open a new window.
2. **Git identity**, kept out of this repo:
   ```sh
   git config --file ~/.gitconfig.local user.name  "Your Name"
   git config --file ~/.gitconfig.local user.email "you@example.com"
   ```
   GitHub's `...@users.noreply.github.com` address keeps your real one out of public commits.
3. **Sign in** to what you use: `gh auth login`, `aws configure sso`, `az login`, `gcloud auth login`.

## Daily use

| Type | What happens |
|---|---|
| → | Accept the grey suggestion |
| Ctrl-R | Fuzzy search in history |
| Ctrl-T / left Option-C | Find a file / jump to a folder below this one |
| `z name` | Jump to a folder you have visited |
| `ll`, `la`, `lt` | List with git status / hidden files / as a tree |
| `asp profile` | Switch AWS profile |
| `assume profile` | Load an AWS profile's credentials into this shell ([Granted](https://granted.dev)) |
| `awho`, `alogin` | Show the current AWS identity / SSO login |
| `assm i-0123...` | Shell on an EC2 instance through SSM |
| `k`, `kctx`, `kns` | kubectl / switch cluster / switch namespace |
| `k9s`, `stern name` | Kubernetes UI / logs from many pods |
| `tfenv install`, `tfenv use` | Install or select a Terraform version |
| `trivy image name`, `grype name` | Scan a container image for vulnerabilities |
| `colima start`, `colima stop` | Start or stop Docker |
| `dive image` | See what each layer of an image adds |
| `lg` | lazygit |
| `t [name]` | Open or rejoin a tmux session ([cheat sheet](docs/tmux.md)) |
| `tldr command` | Short examples for any command |

The prompt always shows the AWS profile and Kubernetes context. Production names are white on red (`nonprod` is not).

Start a command with a space to keep it out of history.

## Docker

Docker runs in a small Linux VM managed by [Colima](https://github.com/abiosoft/colima). It uses memory while running, so it does not start on its own: run `colima start` when you need it. To give it more room: `colima start --cpu 4 --memory 8`.

See [security scanning](docs/security-scanning.md) for `trivy` and `grype` examples.

## Claude Code status line

Shows the folder, git state, Jira ticket, AWS profile with SSO time left, GitHub account, model, context and plan usage, and cost. Anything without data is left out.

To get a red warning when the active GitHub account is wrong for a folder, list your folders in `~/.config/claude-statusline/gh-accounts`. That file is never committed:

```
~/work      my-work-user
~/git       my-personal-user
```

## Two Claude accounts

`claude` uses the personal account and `claudio` the work one. They can run at the same time. Login, settings, history, memory, plugins and MCP servers are separate; `claudio` keeps its own in `~/.claude-work` and shows `WORK` in the status line.

Log in once with `claudio auth login` (add `--sso` if your company uses it), then check the account with `claudio auth status`.

Git, GitHub and AWS logins are still shared. VS Code and the desktop app don't use `claudio`.

## Changing things

[chezmoi](https://www.chezmoi.io) copies the files under `home/` to your home directory.

| Task | Command |
|---|---|
| Edit a config and apply it | `chezmoi edit --apply ~/.zshrc` |
| See what would change | `chezmoi diff` |
| Apply after `git pull` | `chezmoi apply` |
| Keep an edit made directly in `~` | `chezmoi re-add` |
| Add a tool | Add it to `Brewfile`, then `./install.sh` |

## Linux

Only `setup/security.sh` supports Linux. It installs trivy, grype and docker scout.

## Private settings

This repo is public. Put anything private or specific to one machine in `~/.zshrc.local` or `~/.gitconfig.local`, which are never committed. A pre-commit hook runs gitleaks, which catches tokens and keys but **not** account IDs, hostnames, cluster names or email addresses.
