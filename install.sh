#!/usr/bin/env bash
# Установка плагина Proton Mail для Noctalia одной строкой:
#   curl -fsSL https://raw.githubusercontent.com/code-warlord-dev/noctalia-proton-mail/main/install.sh | bash
set -euo pipefail

REPO="code-warlord-dev/noctalia-proton-mail"
DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
PLUGIN_DIR="$DATA_HOME/noctalia-plugins/proton-mail"
VERSION="${VERSION:-}"

log() { printf '\033[1;36m==>\033[0m %s\n' "$*"; }
die() { printf '\033[1;31m[!]\033[0m %s\n' "$*" >&2; exit 1; }
have() { command -v "$1" >/dev/null 2>&1; }

have curl || die "нужен curl"
have tar || die "нужен tar"

if [[ -z "$VERSION" ]]; then
    VERSION="$(curl -fsSL "https://api.github.com/repos/$REPO/releases/latest" 2>/dev/null \
        | sed -n 's/.*"tag_name"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' \
        | head -n1 || true)"
fi
[[ -n "$VERSION" ]] || VERSION="main"

if [[ "$VERSION" == "main" ]]; then
    REF="main"
    ARCHIVE_URL="https://github.com/$REPO/archive/refs/heads/main.tar.gz"
else
    REF="$VERSION"
    [[ "$REF" == v* ]] || REF="v$REF"
    ARCHIVE_URL="https://github.com/$REPO/archive/refs/tags/$REF.tar.gz"
fi

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

log "Загрузка $REPO ($REF)"
curl -fsSL "$ARCHIVE_URL" | tar -xz -C "$TMP_DIR"
SRC_DIR="$(find "$TMP_DIR" -mindepth 1 -maxdepth 1 -type d | head -n1)"
[[ -n "$SRC_DIR" && -f "$SRC_DIR/plugin.toml" ]] || die "не удалось распаковать архив"

if [[ -L "$PLUGIN_DIR" ]]; then
    mkdir -p "$PLUGIN_DIR"
else
    rm -rf "$PLUGIN_DIR"
    mkdir -p "$PLUGIN_DIR"
fi
cp -a "$SRC_DIR/." "$PLUGIN_DIR/"

if have noctalia; then
    noctalia plugins lint "$PLUGIN_DIR" >/dev/null 2>&1 || true
fi

log "Установлено в $PLUGIN_DIR"
if have noctalia && pgrep -x noctalia >/dev/null 2>&1; then
    noctalia msg plugins update local-patched >/dev/null 2>&1 || true
    noctalia msg config-reload >/dev/null 2>&1 || true
    log "Плагин перезагружен в Noctalia"
else
    log "Перезагрузите Noctalia: noctalia msg plugins update local-patched && noctalia msg config-reload"
fi
