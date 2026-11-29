#!/usr/bin/env bash
# Build, check and install the package, then print a summary.
#
#   dev/scripts/build.sh
#
# Runs dev/build-package.R (document -> build on a renv-free copy -> R CMD check
# --as-cran -> install), keeps the full log in dev/build/build.log and ends with
# a short report: version, tarball, check status, NOTEs/WARNINGs, tarball sanity.
set -uo pipefail
# shellcheck source=lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

need Rscript
cd "$ROOT" || exit 1
mkdir -p "$BUILD_DIR"
LOG="$BUILD_DIR/build.log"

step "Building $PKG $VERSION"
echo "Full log: $LOG"
start=$(date +%s)
Rscript --no-init-file dev/build-package.R 2>&1 | tee "$LOG"
rc=${PIPESTATUS[0]}
elapsed=$(( $(date +%s) - start ))

step "Summary"
[ "$rc" -eq 0 ] || die "build-package.R failed (exit $rc) after ${elapsed}s; see $LOG"

tarball="$(tarball_path)" || true
[ -n "${tarball:-}" ] || die "expected tarball $BUILD_DIR/${PKG}_${VERSION}.tar.gz not found"

status_line="$(grep -E '^Status:' "$LOG" | tail -n 1)"
printf 'Package : %s %s\n' "$PKG" "$VERSION"
printf 'Tarball : %s (%s)\n' "${tarball#"$ROOT"/}" "$(human_size "$tarball")"
printf 'Time    : %ss\n' "$elapsed"
printf 'Check   : %s\n' "${status_line:-no Status line found}"

# NOTE / WARNING / ERROR headings from the check output
issues="$(grep -E '\.\.\. (\[[0-9ms/]+\] )?(NOTE|WARNING|ERROR)' "$LOG" || true)"
if [ -n "$issues" ]; then
  warn "Check findings:"
  printf '%s\n' "$issues" | sed 's/^/    /'
fi

# Tarball sanity: maintainer-only material must not ship
leaks="$(tar -tzf "$tarball" | grep -E "^$PKG/(renv|dev|data-raw|\.claude|\.git|\.Rprofile|.*\.RData)" || true)"
if [ -n "$leaks" ]; then
  warn "Files that should not ship in the tarball:"
  printf '%s\n' "$leaks" | sed 's/^/    /'
else
  ok "tarball contains no renv/, dev/, data-raw/, .claude/ or .Rprofile"
fi

printf 'Files   : %s in tarball\n' "$(tar -tzf "$tarball" | wc -l | tr -d ' ')"
printf 'Git     : %s\n' "$(git -C "$ROOT" status --porcelain | wc -l | tr -d ' ') uncommitted change(s), HEAD $(git -C "$ROOT" rev-parse --short HEAD)"

if grep -qE '^Status: .*(ERROR|WARNING)' "$LOG"; then
  die "check reported errors or warnings"
fi
ok "build finished"
echo "Next: dev/scripts/winbuilder.sh   then   dev/scripts/submit-cran.sh"
