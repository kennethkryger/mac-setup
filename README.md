# mac-setup

A ready-made setup for a new Mac: the apps come from one [Brewfile](Brewfile), and [setup.sh](setup.sh) sets up the rest.

## Quick start

On a brand new Mac, open **Terminal** and run:

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/kennethkryger/mac-setup/main/setup.sh)"
```

The script:

1. Asks where to put this repo (default `~/Source/mac-setup`), for your Git name and email, and which SSH key to use if you already have one.
2. Installs Homebrew, which also installs the Xcode Command Line Tools and git.
3. Clones this repo and installs everything in the Brewfile.
4. Sets up your shell, Git, GitHub and dev tools.

The first run takes a while. It asks for your password a few times, your SSH key's passphrase once, and a few yes/no questions. You can run it again at any time. It skips anything that's already done.

## What gets installed

| Category | Apps and tools |
| --- | --- |
| **Shell** | zsh, zsh-completions, Powerlevel10k, iTerm2 |
| **Development** | .NET SDK, Aspire, Node.js, PowerShell, Git, GitHub CLI, Azure CLI, Rancher Desktop, JetBrains Rider, Visual Studio Code, Postman, Azure Storage Explorer, Claude, Claude Code, GitHub Copilot CLI, Linear, Miro, Obsidian, Superwhisper |
| **Communication** | Microsoft Teams, Slack, Logitech G HUB |
| **Applications** | Affinity, CapCut, ChatGPT, Elgato Stream Deck, Elgato Control Center, Google Chrome, Microsoft Edge, Microsoft Word, Microsoft Excel, OneDrive, NordVPN, Parallels Desktop, Parallels Toolbox, PDF Expert, reMarkable, TeamViewer, Todoist |

## What `setup.sh` does

| Step | Automated |
| --- | --- |
| **Homebrew** | Installs Homebrew if it's missing and adds it to `~/.zprofile`. |
| **Repo** | Clones this repo to the folder you chose, or updates it if it's already there. |
| **Brewfile** | Installs everything in the Brewfile. |
| **1. Shell** | Adds completions, Powerlevel10k and SSH key loading to `~/.zshrc`. Optionally makes Homebrew's zsh your login shell. |
| **2. Git and GitHub** | Sets your Git name and email. Uses the SSH key you picked, or creates a new one, and stores its passphrase in the Keychain. Signs in to GitHub, uploads the key as both an authentication key and a signing key, and turns on commit signing, so commits get the **Verified** badge. |
| **3. Development tools** | Sets Rancher Desktop to start with dockerd (moby) and administrative access, so `/var/run/docker.sock` exists for TestContainers. Lists the installed .NET SDKs. Optionally signs you in to Azure and Claude Code. |
| **4. Apps** | Optionally opens the apps you need to sign in to. |

## Left to do by hand

The script prints this list when it finishes:

- **Powerlevel10k:** Open iTerm2 and run `exec zsh`. The wizard starts and offers to install the font it needs.
- **Rancher Desktop:** Open it and check that `docker run hello-world` works. Its defaults only apply on first launch. If Rancher Desktop was already set up, choose dockerd (moby) and administrative access in Preferences yourself.
- **Copilot CLI:** Run `copilot`, then `/login`.
- **Permissions:** Approve apps under **System Settings → Privacy & Security** the first time they ask: TeamViewer, Superwhisper, Logitech G HUB, NordVPN, Parallels and Elgato. macOS doesn't let a script do this.

## Keeping it up to date

```bash
cd ~/Source/mac-setup && git pull
brew update && brew upgrade      # update everything
bash setup.sh                    # install anything new in the Brewfile
brew bundle cleanup              # list what's installed but not in the Brewfile (add --force to remove it)
```

## Want different apps?

Fork this repo and edit the [Brewfile](Brewfile). Then:

1. Change `REPO_URL` at the top of `setup.sh` to your fork.
2. Use your fork's URL in the Quick start command.
