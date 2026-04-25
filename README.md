# workstation

> Workstation-as-code. Reproducible setup for my engineering environment — tools, configs, and dotfiles I rely on daily as an SRE.

---

## Quick Start (new machine)

```bash
git clone https://github.com/youruser/workstation ~/.workstation
cd ~/.workstation
bash bootstrap.sh
```

Or one-liner:

```bash
curl -fsSL https://raw.githubusercontent.com/youruser/workstation/main/bootstrap.sh | bash
```

---

## What's Included

| Category | Tools |
|---|---|
| **Security scanning** | trivy, grype, docker scout |
| **Cloud** | aws-cli, terraform, terragrunt |
| **Containers** | docker, kubectl, helm, k9s, dive |
| **CI/CD** | gh cli, act |
| **Editors** | vscode + extensions |
| **Languages** | python, node, java, php, dotnet |
| **Dotfiles** | zsh, git, aws config, ssh config |

---

## Repository Structure

```
workstation/
├── README.md
├── bootstrap.sh              # Entry point — runs all setup scripts
│
├── docs/
│   ├── security-scanning.md  # trivy, grype, docker scout usage & examples
│   └── tools-reference.md    # General cheatsheet
│
├── setup/
│   ├── core.sh               # Base: git, curl, zsh, brew/apt
│   ├── security.sh           # trivy, grype, docker scout
│   ├── cloud.sh              # aws-cli, terraform
│   ├── containers.sh         # docker, kubectl, helm, k9s, dive
│   ├── languages.sh          # python, node, java, php, dotnet
│   ├── cicd.sh               # gh cli, act
│   └── editors.sh            # vscode + extensions
│
├── dotfiles/
│   ├── .zshrc
│   ├── .gitconfig
│   ├── .aws/config
│   └── .ssh/config.example
│
├── vscode/
│   ├── extensions.txt
│   └── settings.json
│
└── tooling/
    ├── trivy/
    │   └── trivy.yaml
    └── grype/
        └── .grype.yaml
```

---

## Manual Setup (selective)

Run only what you need:

```bash
bash setup/security.sh     # security scanning tools
bash setup/cloud.sh        # cloud tools
bash setup/containers.sh   # container tools
bash setup/editors.sh      # vscode + extensions
```

---

## Security Notes

- **Never commit credentials.** `.aws/credentials`, `.env`, `*.pem`, `*.key` are all in `.gitignore`
- `.aws/config` is committed (profiles, regions, output format) — credentials are not
- `.ssh/config.example` is a template — never commit your actual private keys
- Secrets should live in a password manager or AWS Secrets Manager, not in this repo

---

## Docs

- [Security Scanning Guide](docs/security-scanning.md) — trivy, grype, docker scout usage with real examples

---

## Platform

Primarily tested on **macOS** (Apple Silicon) and **Ubuntu 22.04 LTS**.
Scripts use `brew` on macOS and `apt` on Linux where applicable.