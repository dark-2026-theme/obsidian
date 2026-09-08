#!/usr/bin/env bash
#
# dark-2026 -- Obsidian installer
#
# Copies theme.css and manifest.json into an Obsidian vault's themes directory.
#
#   ./install.sh              install the theme (backs up existing copies)
#   ./install.sh --uninstall  remove the installed theme
#   ./install.sh --help       usage

set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
THEME_NAME="Dark 2026"

bold=''; dim=''; red=''; green=''; yellow=''; reset=''
if [ -t 1 ]; then
  bold=$'\033[1m'; dim=$'\033[2m'; red=$'\033[31m'
  green=$'\033[32m'; yellow=$'\033[33m'; reset=$'\033[0m'
fi

info()  { printf '%s\n' "$*"; }
ok()    { printf '%s✓%s %s\n' "$green" "$reset" "$*"; }
warn()  { printf '%s!%s %s\n' "$yellow" "$reset" "$*" >&2; }
die()   { printf '%s✗%s %s\n' "$red" "$reset" "$*" >&2; exit 1; }

usage() {
  cat <<EOF
${bold}dark-2026 -- Obsidian installer${reset}

Usage: install.sh [options] <vault-path>

Install the Dark 2026 theme into an Obsidian vault.

Options:
  -u, --uninstall   Remove the installed theme (and nothing else)
  -f, --force       Overwrite existing theme without keeping backups
  -h, --help        Show this message

Arguments:
  <vault-path>      Path to your Obsidian vault root directory
                    ${dim}(e.g. ~/Documents/MyVault)${reset}

Examples:
  ./install.sh ~/Documents/MyVault
  ./install.sh --uninstall ~/Documents/MyVault
EOF
}

action='install'
force=0
vault=""

while [ $# -gt 0 ]; do
  case "$1" in
    -u|--uninstall) action='uninstall' ;;
    -f|--force)     force=1 ;;
    -h|--help)      usage; exit 0 ;;
    -*)             usage >&2; die "unknown option: $1" ;;
    *)              vault="$1" ;;
  esac
  shift
done

if [ -z "$vault" ]; then
  usage >&2
  die "vault path is required."
fi

vault="${vault/#\~/$HOME}"
vault="$(cd -- "$vault" 2>/dev/null && pwd)" || die "vault not found: $vault"

THEME_DIR="$vault/.obsidian/themes/$THEME_NAME"

if [ "$action" = 'uninstall' ]; then
  if [ -d "$THEME_DIR" ]; then
    rm -rf "$THEME_DIR"
    ok "Removed $THEME_DIR"
    info "Restart Obsidian and pick another theme under Settings > Appearance."
  else
    info "Nothing to do -- $THEME_NAME is not installed in this vault."
  fi
  exit 0
fi

mkdir -p "$THEME_DIR"

for file in theme.css manifest.json; do
  source="$SCRIPT_DIR/$file"
  target="$THEME_DIR/$file"

  [ -f "$source" ] || die "theme file not found: $source"

  if [ -e "$target" ]; then
    if [ "$force" -eq 1 ]; then
      rm -f "$target"
    else
      backup="$target.$(date +%Y%m%d%H%M%S).bak"
      mv "$target" "$backup"
      warn "Existing file moved to $(basename "$backup")"
    fi
  fi

  cp "$source" "$target"
  ok "Installed $target"
done

cat <<EOF

${bold}$THEME_NAME${reset} installed to vault.

Restart Obsidian and pick ${bold}$THEME_NAME${reset} under
${bold}Settings > Appearance > Theme${reset}.
EOF
