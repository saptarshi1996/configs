#!/usr/bin/env bash
# Set up VS Code and iTerm from this repo on a new machine.
# Usage: ./install.sh [all|settings|extensions|themes|iterm|zshrc|zshrc-omz]...
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VSCODE_USER="$HOME/Library/Application Support/Code/User"
VSCODE_EXT="$HOME/.vscode/extensions"

say() { printf '%s\n' "$*"; }

install_settings() {
  local src="$REPO/vscode.json" dest="$VSCODE_USER/settings.json"
  [ -f "$src" ] || { say "skip: $src not found"; return; }
  mkdir -p "$VSCODE_USER"
  if [ -f "$dest" ] && ! cmp -s "$src" "$dest"; then
    cp "$dest" "$dest.bak.$(date +%Y%m%d%H%M%S)"
    say "backed up existing settings.json"
  fi
  cp "$src" "$dest"
  say "ok: VS Code settings installed"
}

install_extensions() {
  local list="$REPO/vscodeextension"
  command -v code >/dev/null 2>&1 || { say "skip: 'code' command not found"; return; }
  [ -f "$list" ] || { say "skip: $list not found"; return; }
  while IFS= read -r ext; do
    [ -n "$ext" ] || continue
    code --install-extension "$ext" --force >/dev/null && say "ok: $ext"
  done < "$list"
}

install_themes() {
  local dir
  mkdir -p "$VSCODE_EXT"
  for dir in "$REPO"/themes/local.*/; do
    [ -d "$dir" ] || continue
    rm -rf "$VSCODE_EXT/$(basename "$dir")"
    cp -R "$dir" "$VSCODE_EXT/"
    say "ok: $(basename "$dir")"
  done
}

install_iterm() {
  local file="$REPO/themes/Molokai.itermcolors"
  [ -f "$file" ] || { say "skip: $file not found"; return; }
  open "$file"
  say "ok: opened Molokai.itermcolors (pick it in iTerm > Settings > Profiles > Colors)"
}

install_zshrc() {
  local kind="${1:-default}" dest="$HOME/.zshrc" cmds="" f app line
  case "$kind" in default|omz) ;; *) say "zshrc type must be default or omz"; exit 1 ;; esac
  for f in defaultopen customopen; do
    [ -f "$REPO/$f" ] || continue
    while IFS= read -r app || [ -n "$app" ]; do
      [ -n "${app//[[:space:]]/}" ] || continue
      case "$app" in code*|subl*|open*) ;; *) app="open -a $app" ;; esac
      if [ -n "$cmds" ]; then cmds="$cmds && \\
  $app"; else cmds="$app"; fi
    done < "$REPO/$f"
  done
  [ -f "$dest" ] && cp "$dest" "$dest.bak.$(date +%Y%m%d%H%M%S)"
  {
    cat "$REPO/shell/zshrc.$kind"
    printf '\n'
    while IFS= read -r line; do
      if [ "$line" = 'alias openall="{{OPEN_COMMANDS}}"' ]; then
        printf 'alias openall="%s"\n' "$cmds"
      else
        printf '%s\n' "$line"
      fi
    done < "$REPO/shell/zshrc.shared"
  } > "$dest"
  say "ok: ~/.zshrc written ($kind). Restart the terminal."
}

[ $# -gt 0 ] || set -- all
for step in "$@"; do
  case "$step" in
    all) install_settings; install_extensions; install_themes; install_iterm; install_zshrc default ;;
    settings) install_settings ;;
    extensions) install_extensions ;;
    themes) install_themes ;;
    iterm) install_iterm ;;
    zshrc) install_zshrc default ;;
    zshrc-omz) install_zshrc omz ;;
    *) say "unknown step: $step (use all, settings, extensions, themes, iterm, zshrc, zshrc-omz)"; exit 1 ;;
  esac
done
say "Done. Reload VS Code to apply."
