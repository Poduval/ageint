#!/usr/bin/env bash
# Upload the built tarball to win-builder.
#
#   dev/scripts/winbuilder.sh [devel|release|oldrelease]   (default: devel)
#
# Results are emailed to the Maintainer address in DESCRIPTION (15-30 minutes).
set -uo pipefail
# shellcheck source=lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

need curl
case "${1:-devel}" in
  devel)      dir="R-devel" ;;
  release)    dir="R-release" ;;
  oldrelease) dir="R-oldrelease" ;;
  *) die "usage: winbuilder.sh [devel|release|oldrelease]" ;;
esac

tarball="$(tarball_path)" || true
[ -n "${tarball:-}" ] || die "no tarball for $PKG $VERSION; run dev/scripts/build.sh first"

step "Uploading $(basename "$tarball") to win-builder ($dir)"
printf 'Size       : %s\n' "$(human_size "$tarball")"
printf 'Maintainer : %s (results are emailed here)\n' "$(tarball_maintainer "$tarball")"

if curl --fail --silent --show-error -T "$tarball" "ftp://win-builder.r-project.org/$dir/"; then
  ok "upload finished (win-builder gives no confirmation; expect the email in 15-30 min)"
else
  die "upload failed"
fi
