<div align="center">

# Mac Setup

**From a brand new Mac to a machine that's ready to code, with one command.**

[![macOS](https://img.shields.io/badge/macOS-000000?style=for-the-badge&logo=apple&logoColor=white)](#-quick-start)
[![Homebrew](https://img.shields.io/badge/Homebrew-FBB040?style=for-the-badge&logo=homebrew&logoColor=black)](Brewfile)
[![Bash](https://img.shields.io/badge/setup.sh-4EAA25?style=for-the-badge&logo=gnubash&logoColor=white)](setup.sh)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue?style=for-the-badge)](LICENSE.md)

[Quick start](#-quick-start) · [How it works](#-how-it-works) · [What gets installed](#-what-gets-installed) · [Left to do by hand](#-left-to-do-by-hand)

</div>

---

## ⚡ Quick start

Open **Terminal** (<kbd>⌘</kbd> <kbd>Space</kbd>, type *Terminal*, press <kbd>Return</kbd>) and paste:

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/kennethkryger/mac-setup/main/setup.sh)"
```

That's it. The script takes it from there.

> [!NOTE]
> The first run takes a while. Expect to:
> - Type your password a few times, for Homebrew and some app installers.
> - Type your SSH key's passphrase once.
> - Sign in to GitHub in your browser.
> - Answer a few yes/no questions.
>
> You need an admin account on the Mac.

> [!TIP]
> **Safe to run again.** Each step skips anything that's already done. If you already have the repo, run `bash setup.sh` from inside it.

## 🧭 How it works

| | Step | What happens | What you're asked |
| :-: | --- | --- | --- |
| ❓ | **Questions** | Asks for the details it needs before the long installs start. | Where to put the repo (default `~/Source/mac-setup`, asked only when you use the Quick start command) · Your Git name and email · Which SSH key to use, if you already have one |
| 🍺 | **Homebrew** | Installs Homebrew if it's missing, together with the Xcode Command Line Tools (which include git). Adds Homebrew to `~/.zprofile`. | Your password |
| 📥 | **Repo** | Clones this repo, or pulls the latest changes if it's already there. If you run the script from inside the repo, it uses that copy as it is. | — |
| 📦 | **Brewfile** | Trusts the Brewfile's formulae and casks from third-party taps (Aspire), which Homebrew won't install otherwise. Installs everything in the [Brewfile](Brewfile). | Your password, for some installers |
| 🐚 | **Shell** | Adds completions, Powerlevel10k and SSH key loading to `~/.zshrc`. | *Make Homebrew's zsh your login shell?* |
| 🔐 | **Git and GitHub** | Sets your Git name and email. Uses the SSH key you picked, or creates a new one, and stores its passphrase in the Keychain. Signs you in to GitHub, uploads the key as an authentication key and a signing key, and turns on commit signing, so your commits get the **Verified** badge. | Your SSH key's passphrase · GitHub sign-in in the browser |
| 🛠️ | **Dev tools** | On Rancher Desktop's first start, sets it to dockerd (moby) with administrative access, so `/var/run/docker.sock` exists for TestContainers. Lists the installed .NET SDKs. | *Sign in to Azure?* (only if you aren't signed in already) · *Sign in to Claude Code?* |
| 🔑 | **Apps** | Opens the apps you need to sign in to, if you want. | *Open the apps you need to sign in to?* |
| ✅ | **Checklist** | Prints what's left to do by hand. | — |

## 📦 What gets installed

<details>
<summary><b>🐚 Shell</b> · 4 tools</summary>

| App | What it's for |
| --- | --- |
| iTerm2 | Terminal app |
| Powerlevel10k | A fast, informative zsh prompt |
| zsh | Homebrew's own zsh, which `brew upgrade` keeps up to date |
| zsh-completions | Extra tab completions for zsh |

</details>

<details>
<summary><b>🛠️ Development</b> · 19 apps and tools</summary>

| App | What it's for |
| --- | --- |
| Aspire | The Aspire CLI |
| Azure CLI | `az`: Azure from the terminal |
| Azure Storage Explorer | Browse Azure Storage accounts |
| Claude | Claude desktop app |
| Claude Code | Claude's coding agent in the terminal |
| Git | Homebrew's own Git, which `brew upgrade` keeps up to date |
| GitHub CLI | `gh`: GitHub from the terminal |
| GitHub Copilot CLI | Copilot in the terminal |
| JetBrains Rider | .NET IDE |
| Linear | Issue tracking |
| Miro | Online whiteboard |
| .NET SDK | Build and run .NET apps |
| Node.js | JavaScript runtime, with npm |
| Obsidian | Markdown notes |
| Postman | API testing |
| PowerShell | PowerShell for macOS |
| Rancher Desktop | Docker containers and Kubernetes |
| Superwhisper | Voice dictation |
| Visual Studio Code | Code editor |

</details>

<details>
<summary><b>💬 Communication</b> · 3 apps</summary>

| App | What it's for |
| --- | --- |
| Logitech G HUB | Settings for Logitech G headsets, mice and keyboards |
| Microsoft Teams | Chat and meetings |
| Slack | Team chat |

</details>

<details>
<summary><b>🧰 Applications</b> · 17 apps</summary>

| App | What it's for |
| --- | --- |
| Affinity | Design, photo editing and page layout |
| CapCut | Video editing |
| ChatGPT | ChatGPT desktop app |
| Elgato Control Center | Control Elgato lights |
| Elgato Stream Deck | Stream Deck software |
| Google Chrome | Web browser |
| Microsoft Edge | Web browser |
| Microsoft Excel | Spreadsheets |
| Microsoft Word | Documents |
| NordVPN | VPN |
| OneDrive | Microsoft cloud storage |
| Parallels Desktop | Windows and Linux virtual machines |
| Parallels Toolbox | A collection of small Mac utilities |
| PDF Expert | Read, edit and sign PDFs |
| reMarkable | Desktop app for the reMarkable tablet |
| TeamViewer | Remote desktop |
| Todoist | To-do lists |

</details>

## ✅ Left to do by hand

The script prints this list when it finishes:

- [ ] **Powerlevel10k:** Open iTerm2 and run `exec zsh`. The wizard starts and offers to install the font it needs.
- [ ] **Docker:** When Rancher Desktop is running, check that `docker run hello-world` works.
- [ ] **Copilot CLI:** Run `copilot`, then `/login`.
- [ ] **Permissions:** Approve apps under **System Settings → Privacy & Security** the first time they ask: TeamViewer, Superwhisper, Logitech G HUB, NordVPN, Parallels and Elgato.

> [!IMPORTANT]
> The script only sets up Rancher Desktop if it has **never been started** on this Mac. If it was already set up, choose **dockerd (moby)** and **administrative access** in its Preferences yourself.

> [!NOTE]
> macOS doesn't let scripts approve apps under Privacy & Security, so you have to do that step yourself.

## 🔄 Keeping it up to date

```bash
cd ~/Source/mac-setup && git pull
brew update && brew upgrade      # update everything
bash setup.sh                    # install anything new in the Brewfile
brew bundle cleanup              # list what's installed but not in the Brewfile (add --force to remove it)
```

## 🍴 Want different apps?

1. Fork this repo and edit the [Brewfile](Brewfile).
2. Change `REPO_URL` at the top of [`setup.sh`](setup.sh) to your fork.
3. Use your fork's URL in the Quick start command.

## 📄 License

[MIT](LICENSE.md) © Kenneth Kryger
