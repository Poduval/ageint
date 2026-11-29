# Shared helpers for the dev/scripts/*.sh tools. Sourced, not executed.

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
BUILD_DIR="$ROOT/dev/build"

if [ -t 1 ]; then
  BOLD=$'\033[1m'; RED=$'\033[31m'; GREEN=$'\033[32m'
  YELLOW=$'\033[33m'; BLUE=$'\033[34m'; RESET=$'\033[0m'
else
  BOLD=""; RED=""; GREEN=""; YELLOW=""; BLUE=""; RESET=""
fi

step() { printf '\n%s==> %s%s\n' "$BOLD$BLUE" "$*" "$RESET"; }
ok()   { printf '%s✔ %s%s\n' "$GREEN" "$*" "$RESET"; }
warn() { printf '%s! %s%s\n' "$YELLOW" "$*" "$RESET"; }
die()  { printf '%s✘ %s%s\n' "$RED" "$*" "$RESET" >&2; exit 1; }

need() { command -v "$1" >/dev/null 2>&1 || die "'$1' not found on PATH"; }

# Package name and version from DESCRIPTION
pkg_field() { sed -n "s/^$1:[[:space:]]*//p" "$ROOT/DESCRIPTION" | head -n 1; }
PKG="$(pkg_field Package)"
VERSION="$(pkg_field Version)"

# Tarball for the current DESCRIPTION version (empty if not built)
tarball_path() {
  local t="$BUILD_DIR/${PKG}_${VERSION}.tar.gz"
  [ -f "$t" ] && printf '%s' "$t"
}

human_size() { du -h "$1" | cut -f1 | tr -d ' '; }

# "Name <email>" of the maintainer, read from the built tarball's DESCRIPTION
tarball_maintainer() {
  tar -xOzf "$1" "$PKG/DESCRIPTION" | sed -n 's/^Maintainer:[[:space:]]*//p' | head -n 1
}
