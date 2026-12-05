#!/bin/bash
# macOS setup for the work (Brex) laptop. Much smaller than install-macos.sh:
# Homebrew, nvm and Xcode are expected to be set up by IT already, so they are
# only checked. Installs pnpm + safe-chain, hooks .zshrc.work into the existing
# ~/.zshrc (never overwrites it) and copies Hyper config + skills.
# Safe to re-run.

cd "$(dirname "$0")" || exit 1
DOTFILES=$(pwd)

TODO=""
FAILED=""
todo() { TODO="$TODO\n  - $1"; }
fail() { FAILED="$FAILED\n  - $1"; echo "!!! failed: $1"; }
step() { echo; echo "### $1 ###"; }
have() { command -v "$1" >/dev/null 2>&1; }

load_nvm() {
  export NVM_DIR="${NVM_DIR:-$HOME/.nvm}"
  # nvm.sh returns non-zero when no default alias exists yet.
  [ -s "$NVM_DIR/nvm.sh" ] && . "$NVM_DIR/nvm.sh" || true
}

step "xcode (check only)"
if ! xcode-select -p >/dev/null 2>&1; then
  todo "install the Xcode Command Line Tools: xcode-select --install"
elif ! xcrun clang --version >/dev/null 2>&1; then
  todo "accept the Xcode license: sudo xcodebuild -license accept"
elif [ -d /Applications/Xcode.app ] && ! xcodebuild -checkFirstLaunchStatus >/dev/null 2>&1; then
  todo "finish Xcode's first launch: sudo xcodebuild -runFirstLaunch"
else
  echo "ok: $(xcode-select -p)"
fi

step "homebrew"
if have brew || [ -x /opt/homebrew/bin/brew ] || [ -x /usr/local/bin/brew ]; then
  echo "ok"
else
  # The installer asks for your password, so it can't run unattended here.
  # .zshrc.work loads brew into new shells once it's installed.
  todo 'install Homebrew (needs your password), then re-run this script:
      /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"'
fi

step "nvm + node (check only)"
load_nvm
if ! have nvm; then
  fail "nvm not found in \$NVM_DIR ($NVM_DIR)"
elif ! have node; then
  todo "no node active in nvm: nvm install --lts && nvm alias default 'lts/*', then re-run this script"
else
  echo "node $(node -v) from $(command -v node)"
fi

step "pnpm, safe-chain"
if have npm; then
  for p in pnpm @aikidosec/safe-chain; do
    npm ls -g --depth=0 "$p" >/dev/null 2>&1 && echo "already installed: $p" \
      || npm install -g "$p" || fail "npm install -g $p"
  done
  # setup writes its own source line into ~/.zshrc; only run it once.
  if have safe-chain && ! grep -q 'safe-chain' "$HOME/.zshrc" 2>/dev/null; then
    safe-chain setup || fail "safe-chain setup"
  fi
else
  echo "skipped: no npm (see nvm step)"
fi

step "oh-my-zsh, z, atuin"
if [ -d "$HOME/.oh-my-zsh" ]; then
  echo "oh-my-zsh: already installed"
else
  # KEEP_ZSHRC: never touch the company ~/.zshrc.
  RUNZSH=no CHSH=no KEEP_ZSHRC=yes sh -c \
    "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended \
    || fail "oh-my-zsh"
fi
# z.sh pinned to a reviewed commit (not master), so upstream changes can't
# land in every new shell unreviewed.
Z_SHA=d37a763a6a30e1b32766fecc3b8ffd6127f8a0fd
if [ -f "$HOME/z.sh" ]; then
  echo "z.sh: already installed"
else
  curl -fsSL -o "$HOME/z.sh" "https://raw.githubusercontent.com/rupa/z/$Z_SHA/z.sh" || fail "z.sh"
fi
if have atuin; then
  echo "atuin: already installed"
else
  for b in /opt/homebrew/bin/brew /usr/local/bin/brew; do
    [ -x "$b" ] && eval "$("$b" shellenv)" && break
  done
  if have brew; then
    brew install atuin || fail "brew install atuin"
  else
    echo "skipped atuin: no homebrew (see homebrew step)"
  fi
fi

step "conda (miniforge)"
if [ -x "$HOME/miniforge3/bin/conda" ] || [ -x "$HOME/miniconda3/bin/conda" ] || [ -x "$HOME/anaconda3/bin/conda" ] || have conda; then
  echo "already installed"
else
  # User-local install, no password needed.
  tmp=$(mktemp -d)
  if ! { curl -fsSL -o "$tmp/miniforge.sh" \
           "https://github.com/conda-forge/miniforge/releases/latest/download/Miniforge3-MacOSX-$(uname -m).sh" \
         && bash "$tmp/miniforge.sh" -b -p "$HOME/miniforge3"; }; then
    fail "miniforge"
  fi
  rm -rf "$tmp"
fi

step "aws cli"
if have aws; then
  echo "already installed: $(aws --version 2>&1)"
elif have brew; then
  brew install awscli || fail "brew install awscli"
else
  echo "skipped aws cli: no homebrew (see homebrew step)"
fi

step "docker desktop"
# The cask asks for sudo, so it is left to you when there is no terminal to ask in.
if [ -d /Applications/Docker.app ] || have docker; then
  echo "already installed"
elif have brew && sudo -n true 2>/dev/null; then
  brew install --cask docker-desktop || fail "brew install --cask docker-desktop"
else
  todo "install Docker Desktop (needs your password), then open it once to accept its terms:
      brew install --cask docker-desktop && open -a Docker"
fi

step "zshrc (append only)"
cp "$DOTFILES/.zshrc.work" "$HOME/.zshrc.work" || fail "copy .zshrc.work"
HOOK='[ -f "$HOME/.zshrc.work" ] && source "$HOME/.zshrc.work"'
if grep -qF '.zshrc.work' "$HOME/.zshrc" 2>/dev/null; then
  echo "already hooked into ~/.zshrc"
else
  [ -f "$HOME/.zshrc" ] && cp -p "$HOME/.zshrc" "$HOME/.zshrc.bak.$(date +%Y%m%d%H%M%S)"
  printf '\n# dotfiles: work additions (github.com/luizcieslak/dotfiles)\n%s\n' "$HOOK" >> "$HOME/.zshrc" \
    && echo "appended hook to ~/.zshrc (backup saved next to it)" \
    || fail "append to ~/.zshrc"
fi

step "hyper"
if [ -d /Applications/Hyper.app ]; then
  echo "already installed"
else
  todo "install Hyper: brew install --cask hyper"
fi

step "copying hyper config + skills"
sh "$DOTFILES/copy.sh" --work || fail "copy.sh --work"

echo
if [ -n "$FAILED" ]; then printf "### failed:%b\n" "$FAILED"; fi
if [ -n "$TODO" ]; then printf "### left for you:%b\n" "$TODO"; fi
[ -z "$FAILED$TODO" ] && echo "### all done. open a new terminal. ###"
[ -z "$FAILED" ]
