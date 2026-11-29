#!/usr/bin/env bash
# Submit the built tarball to CRAN through the web submission form.
#
#   dev/scripts/submit-cran.sh
#
# Mirrors devtools::submit_cran(): uploads the tarball plus cran-comments.md,
# then confirms the policy check. CRAN then emails a confirmation link to the
# maintainer that you must click to finish the submission.
set -uo pipefail
# shellcheck source=lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

need curl
URL="https://xmpalantir.wu.ac.at/cransubmit/index2.php"
cd "$ROOT" || exit 1

tarball="$(tarball_path)" || true
[ -n "${tarball:-}" ] || die "no tarball for $PKG $VERSION; run dev/scripts/build.sh first"
[ -f cran-comments.md ] || die "cran-comments.md not found"

step "Pre-submission checks"
maint="$(tarball_maintainer "$tarball")"
name="$(printf '%s' "$maint" | sed 's/[[:space:]]*<.*$//')"
email="$(printf '%s' "$maint" | sed -n 's/.*<\(.*\)>.*/\1/p')"
[ -n "$name" ] && [ -n "$email" ] || die "could not read Maintainer from the tarball"

problems=0
if [ -n "$(git status --porcelain)" ]; then warn "uncommitted changes in the working tree"; problems=1; fi
if [ "$(git rev-parse HEAD)" != "$(git rev-parse '@{u}' 2>/dev/null || echo none)" ]; then
  warn "HEAD is not the same as the pushed upstream commit"; problems=1
fi
stale="$(find DESCRIPTION NEWS.md cran-comments.md R man vignettes data -type f -newer "$tarball" 2>/dev/null | head -n 1)"
if [ -n "$stale" ]; then
  warn "$stale is newer than the tarball; rebuild with dev/scripts/build.sh"; problems=1
fi
printf 'Package    : %s %s\n' "$PKG" "$VERSION"
printf 'Tarball    : %s (%s)\n' "${tarball#"$ROOT"/}" "$(human_size "$tarball")"
printf 'Maintainer : %s <%s>\n' "$name" "$email"
printf 'Git        : HEAD %s\n' "$(git rev-parse --short HEAD)"
[ "$problems" -eq 0 ] && ok "tree is clean, pushed and the tarball is current"

step "cran-comments.md (sent as the submission comment)"
sed 's/^/    /' cran-comments.md

printf '\n%sThis sends %s %s to CRAN and cannot be undone.%s\n' "$BOLD" "$PKG" "$VERSION" "$RESET"
printf 'Type the version (%s) to continue, anything else aborts: ' "$VERSION"
read -r answer
[ "$answer" = "$VERSION" ] || die "aborted, nothing was sent"

step "Uploading package and comments"
body="$(mktemp)"; trap 'rm -f "$body"' EXIT
final="$(curl --silent --show-error --fail -L -o "$body" -w '%{url_effective}' \
  -F "pkg_id=" --form-string "name=$name" --form-string "email=$email" \
  -F "uploaded_file=@$tarball;type=application/x-gzip" \
  --form-string "comment=$(cat cran-comments.md)" \
  -F "upload=Upload package" "$URL")" || die "upload failed"
pkg_id="$(printf '%s' "$final" | sed -n 's/.*[?&]pkg_id=\([^&]*\).*/\1/p')"
[ -n "$pkg_id" ] || die "CRAN did not return a submission id (final URL: $final). Check the form by hand: https://cran.r-project.org/submit.html"
ok "uploaded, submission id $pkg_id"

step "Confirming the policy check"
final="$(curl --silent --show-error --fail -L -o "$body" -w '%{url_effective}' \
  --form-string "pkg_id=$pkg_id" --form-string "name=$name" --form-string "email=$email" \
  -F "policy_check=1/" -F "submit=Submit package" "$URL")" || die "confirmation failed"
case "$final" in
  *submit.php*) die "CRAN rejected the confirmation; submit by hand at https://cran.r-project.org/submit.html" ;;
esac
ok "submitted"
echo "CRAN has emailed $email: click the confirmation link in that message to finish."
