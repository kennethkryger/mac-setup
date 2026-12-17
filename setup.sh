#!/usr/bin/env bash
#
# setup.sh - sets up a new Mac: Homebrew, this repo, the Brewfile and the rest.
#
# On a brand new Mac:
#   /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/kennethkryger/mac-setup/main/setup.sh)"
#
# Later, from the repo:
#   bash ~/Source/mac-setup/setup.sh
#
# You can run it again at any time: each step skips anything that's already done.
# Steps that can't be scripted are listed at the end.

set -o pipefail

REPO_URL="https://github.com/kennethkryger/mac-setup.git"   # change this in your fork
SSH_KEY="" NEW_KEY=""
COMPUTER_NAME="$(scutil --get ComputerName)"
TODO=()

step()   { printf '\n\033[1;34m==> %s\033[0m\n' "$*"; }
ok()     { printf '    \033[32m✓\033[0m %s\n' "$*"; }
warn()   { printf '    \033[33m!\033[0m %s\n' "$*"; }
fail()   { printf '    \033[31m✗\033[0m %s\n' "$*" >&2; exit 1; }
ask()    { local r; read -r -p "    $* [y/N] " r; [[ "$r" =~ ^[Yy] ]]; }
prompt() { local r; read -r -p "    $2${3:+ [$3]}: " r; printf -v "$1" '%s' "${r:-$3}"; }  # prompt VAR "Question" "default"
todo()   { TODO+=("$*"); }
find_brew() {
  local b
  for b in /opt/homebrew/bin/brew /usr/local/bin/brew; do
    if [[ -x "$b" ]]; then echo "$b"; return; fi
  done
}

# Running from a cloned repo, or straight from curl?
SCRIPT_DIR=""
if [[ -n "${BASH_SOURCE[0]:-}" && -f "${BASH_SOURCE[0]}" ]]; then
  SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
fi

# --------------------------------------------------------------------------
step "A few questions first"

if [[ -n "$SCRIPT_DIR" && -f "$SCRIPT_DIR/Brewfile" ]]; then
  REPO_DIR="$SCRIPT_DIR"
  ok "Using the repo in $REPO_DIR"
else
  # shellcheck disable=SC2088  # the tilde is expanded below
  prompt REPO_DIR "Where should the mac-setup repo go?" "~/Source/mac-setup"
  REPO_DIR="${REPO_DIR/#\~/$HOME}"
fi

# Calling git before the Command Line Tools are installed opens an install dialog
CURRENT_NAME="" CURRENT_EMAIL="" CURRENT_SIGNING=""
if [[ -x "$(xcode-select -p 2>/dev/null)/usr/bin/git" ]]; then
  CURRENT_NAME="$(git config --global user.name)"
  CURRENT_EMAIL="$(git config --global user.email)"
  CURRENT_SIGNING="$(git config --global user.signingkey)"
fi
GIT_NAME="" GIT_EMAIL=""
while [[ -z "$GIT_NAME" ]]; do
  prompt GIT_NAME "Your name for Git commits" "$CURRENT_NAME"
done
while [[ "$GIT_EMAIL" != *@* ]]; do
  prompt GIT_EMAIL "Your email for Git commits (must be verified on GitHub)" "$CURRENT_EMAIL"
done

# SSH keys already on this Mac: a private key with a matching .pub file
EXISTING_KEYS=()
for pub in "$HOME"/.ssh/*.pub; do
  key="${pub%.pub}"
  [[ -f "$pub" && -f "$key" ]] || continue
  [[ "$(awk '{print $1}' "$pub")" == "ssh-dss" ]] && continue   # GitHub doesn't accept DSA keys
  EXISTING_KEYS+=("$key")
done

if (( ${#EXISTING_KEYS[@]} )); then
  echo "    SSH keys on this Mac:"
  DEFAULT_CHOICE=1
  for i in "${!EXISTING_KEYS[@]}"; do
    key="${EXISTING_KEYS[i]}"
    printf '      %d) %-20s %s\n' $((i + 1)) "${key##*/}" "$(ssh-keygen -lf "$key.pub" | sed -E 's/^[0-9]+ [^ ]+ //')"
    [[ "$CURRENT_SIGNING" == "$key.pub" ]] && DEFAULT_CHOICE=$((i + 1))
  done
  NEW_CHOICE=$(( ${#EXISTING_KEYS[@]} + 1 ))
  printf '      %d) Create a new key\n' "$NEW_CHOICE"

  CHOICE=""
  until [[ "$CHOICE" =~ ^[1-9][0-9]*$ ]] && (( CHOICE <= NEW_CHOICE )); do
    prompt CHOICE "Which SSH key should be used for GitHub?" "$DEFAULT_CHOICE"
  done
  if (( CHOICE < NEW_CHOICE )); then
    SSH_KEY="${EXISTING_KEYS[CHOICE - 1]}"
  fi
fi

if [[ -z "$SSH_KEY" ]]; then   # new key: id_ed25519, or id_ed25519_2, _3 … if that name is taken
  SSH_KEY="$HOME/.ssh/id_ed25519" n=2
  while [[ -e "$SSH_KEY" ]]; do SSH_KEY="$HOME/.ssh/id_ed25519_$n"; n=$((n + 1)); done
  NEW_KEY=1
fi

# --------------------------------------------------------------------------
step "Homebrew"

BREW="$(find_brew)"
if [[ -z "$BREW" ]]; then
  # Also installs the Xcode Command Line Tools, which include git
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)" \
    || fail "Homebrew installation failed"
  BREW="$(find_brew)"
  [[ -n "$BREW" ]] || fail "Couldn't find Homebrew after installing it"
fi
eval "$("$BREW" shellenv)"
ok "Homebrew is installed in $HOMEBREW_PREFIX"

if ! grep -qs 'brew shellenv' "$HOME/.zprofile"; then
  echo "eval \"\$($BREW shellenv)\"" >> "$HOME/.zprofile"
  ok "Added Homebrew to ~/.zprofile"
fi

# --------------------------------------------------------------------------
step "mac-setup repo"

if [[ "$REPO_DIR" == "$SCRIPT_DIR" ]]; then
  ok "Repo is in $REPO_DIR"
elif [[ -d "$REPO_DIR/.git" ]]; then
  if git -C "$REPO_DIR" pull --ff-only -q; then
    ok "Updated $REPO_DIR"
  else
    warn "Couldn't update $REPO_DIR. Using it as it is."
  fi
elif [[ -n "$(ls -A "$REPO_DIR" 2>/dev/null)" ]]; then
  fail "$REPO_DIR already exists and isn't empty. Run the script again and choose another folder."
else
  mkdir -p "$(dirname "$REPO_DIR")"
  git clone -q "$REPO_URL" "$REPO_DIR" || fail "Couldn't clone $REPO_URL"
  ok "Cloned to $REPO_DIR"
fi

# --------------------------------------------------------------------------
step "Brewfile"

# Homebrew only loads formulae and casks from third-party taps that you trust.
# Trust just the ones the Brewfile names (like microsoft/aspire/aspire), not their whole taps.
if brew trust --help >/dev/null 2>&1; then
  while read -r kind name; do
    flag="--formula"; [[ "$kind" == cask ]] && flag="--cask"
    if brew tap "${name%/*}" >/dev/null 2>&1 && brew trust "$flag" "$name" >/dev/null; then
      ok "Trusted $name"
    else
      warn "Couldn't trust $name. Run 'brew trust $flag $name' yourself."
    fi
  done < <(sed -nE 's#^(brew|cask) "([^"/]+/[^"/]+/[^"/]+)".*#\1 \2#p' "$REPO_DIR/Brewfile")
fi

if brew bundle check --file="$REPO_DIR/Brewfile" >/dev/null 2>&1; then
  ok "Everything in the Brewfile is installed"
else
  brew bundle --file="$REPO_DIR/Brewfile" \
    || warn "Some Brewfile entries failed. Run the script again later."
fi

# --------------------------------------------------------------------------
step "1. Shell"

if grep -qs '# >>> mac-setup >>>' "$HOME/.zshrc"; then
  # shellcheck disable=SC2088  # the tilde is only shown, not expanded
  ok "~/.zshrc is already set up"
else
  cat >> "$HOME/.zshrc" <<'EOF'

# >>> mac-setup >>>
FPATH="$HOMEBREW_PREFIX/share/zsh-completions:$FPATH"
autoload -Uz compinit && compinit
source "$HOMEBREW_PREFIX/share/powerlevel10k/powerlevel10k.zsh-theme"
[[ -f ~/.p10k.zsh ]] && source ~/.p10k.zsh
ssh-add --apple-load-keychain -q 2>/dev/null
# <<< mac-setup <<<
EOF
  ok "Added completions, Powerlevel10k and SSH key loading to ~/.zshrc"
fi
chmod go-w "$HOMEBREW_PREFIX/share" 2>/dev/null

BREW_ZSH="$HOMEBREW_PREFIX/bin/zsh"
if [[ "$SHELL" == "$BREW_ZSH" ]]; then
  ok "Login shell is Homebrew's zsh"
elif ask "Make Homebrew's zsh your login shell?"; then
  grep -qxF "$BREW_ZSH" /etc/shells || echo "$BREW_ZSH" | sudo tee -a /etc/shells >/dev/null
  chsh -s "$BREW_ZSH" && ok "Login shell changed (new terminals only)"
fi
todo "Open iTerm2 and run 'exec zsh' to start the Powerlevel10k wizard"

# --------------------------------------------------------------------------
step "2. Git and GitHub"

git config --global user.name "$GIT_NAME"
git config --global user.email "$GIT_EMAIL"
ok "Git user: $GIT_NAME <$GIT_EMAIL>"

mkdir -p "$HOME/.ssh" && chmod 700 "$HOME/.ssh"
if [[ -n "$NEW_KEY" ]]; then
  ssh-keygen -t ed25519 -C "$COMPUTER_NAME" -f "$SSH_KEY" || fail "Couldn't create an SSH key"
  ok "Created SSH key $SSH_KEY"
else
  ok "Using SSH key $SSH_KEY"
fi
ssh-add --apple-use-keychain "$SSH_KEY"

# Point GitHub at the chosen key. The block is replaced on every run.
SSH_CONFIG="$HOME/.ssh/config"
touch "$SSH_CONFIG" && chmod 600 "$SSH_CONFIG"
sed -i '' '/^# >>> mac-setup >>>$/,/^# <<< mac-setup <<<$/d' "$SSH_CONFIG"
[[ -s "$SSH_CONFIG" && -n "$(tail -c1 "$SSH_CONFIG")" ]] && echo >> "$SSH_CONFIG"
cat >> "$SSH_CONFIG" <<EOF
# >>> mac-setup >>>
Host github.com
  AddKeysToAgent yes
  UseKeychain yes
  IdentityFile $SSH_KEY
# <<< mac-setup <<<
EOF
# shellcheck disable=SC2088  # the tilde is only shown, not expanded
ok "~/.ssh/config uses ${SSH_KEY##*/} for GitHub"

SCOPES="admin:public_key,admin:ssh_signing_key"
if ! gh auth status -h github.com >/dev/null 2>&1; then
  gh auth login -h github.com --git-protocol ssh --skip-ssh-key --web --scopes "$SCOPES"
elif ! gh auth status -h github.com 2>&1 | grep -q 'admin:ssh_signing_key'; then
  gh auth refresh -h github.com --scopes "$SCOPES"
fi

if gh auth status -h github.com >/dev/null 2>&1; then
  PUBKEY="$(awk '{print $2}' "$SSH_KEY.pub")"
  KEYS_ON_GITHUB="$(gh ssh-key list 2>/dev/null)"
  for type in authentication signing; do
    if printf '%s\n' "$KEYS_ON_GITHUB" | grep -F "$PUBKEY" | grep -qw "$type"; then
      ok "SSH key is on GitHub as a $type key"
    elif gh ssh-key add "$SSH_KEY.pub" --type "$type" --title "$COMPUTER_NAME"; then
      ok "Uploaded SSH key to GitHub as a $type key"
    else
      warn "Couldn't upload the $type key. Add it under GitHub → Settings → SSH and GPG keys."
    fi
  done
else
  warn "Not signed in to GitHub. Run the script again to retry."
fi

git config --global gpg.format ssh
git config --global user.signingkey "$SSH_KEY.pub"
git config --global commit.gpgsign true
ok "Commits are signed with $SSH_KEY"

# --------------------------------------------------------------------------
step "3. Development tools"

# Only on Rancher Desktop's first start (it creates ~/.rd then); otherwise its settings are left alone.
RDCTL="/Applications/Rancher Desktop.app/Contents/Resources/resources/darwin/bin/rdctl"
if [[ -d "$HOME/.rd" ]]; then
  ok "Rancher Desktop has been set up before. Leaving its settings alone."
elif [[ -x "$RDCTL" ]]; then
  if "$RDCTL" start --container-engine.name=moby --application.admin-access=true; then
    ok "Starting Rancher Desktop with dockerd (moby) and administrative access"
  else
    warn "Couldn't start Rancher Desktop. Open it and set these in Preferences instead."
  fi
else
  warn "Rancher Desktop isn't installed"
fi
todo "When Rancher Desktop is running, check that 'docker run hello-world' works"

if command -v dotnet >/dev/null; then
  ok ".NET SDKs: $(dotnet --list-sdks | awk '{print $1}' | paste -sd ' ' -)"
fi

if az account show >/dev/null 2>&1; then
  ok "Signed in to Azure"
elif ask "Sign in to Azure now?"; then
  az login
fi

if ask "Sign in to Claude Code now? (skip if you already have)"; then
  claude auth login
fi
todo "Run 'copilot' and then /login"

# --------------------------------------------------------------------------
step "4. Apps"

if ask "Open the apps you need to sign in to?"; then
  for app in "Microsoft Word" "Microsoft Teams" "OneDrive" "Slack" "Linear" \
             "Miro" "Todoist" "Obsidian" "Claude" "ChatGPT"; do
    open -a "$app" 2>/dev/null || warn "Couldn't open $app"
  done
fi
todo "Approve permissions under System Settings → Privacy & Security (TeamViewer, Superwhisper, Logitech G HUB, NordVPN, Parallels, Elgato)"

# --------------------------------------------------------------------------
step "Done. Left to do by hand:"
for t in "${TODO[@]}"; do printf '    • %s\n' "$t"; done
echo
