# Maintainer build script. Run from the repo root in a FRESH R session.
# Output tarballs go to dev/build/ (gitignored); publish releases via git tags.
#
# The build, check and install run on a temporary copy of the repo without
# renv/, .git and .Rprofile: renv/library contains broken symlinks that make
# `R CMD build` fail, and the renv profile would otherwise be loaded by the
# build subprocesses.

library(devtools)

document()

dir.create("dev/build", showWarnings = FALSE, recursive = TRUE)
out <- normalizePath("dev/build", mustWork = TRUE)

# Clean copy of the package source
src <- file.path(tempfile("ageint-build-"), "ageint")
dir.create(src, recursive = TRUE)
top <- list.files(".", all.files = TRUE, no.. = TRUE)
top <- setdiff(top, c(".git", "renv", ".Rprofile", ".Rproj.user", ".RData"))
invisible(file.copy(top, src, recursive = TRUE))

# Run R subprocesses without the renv profile
empty_profile <- tempfile("Rprofile-")
file.create(empty_profile)
Sys.setenv(R_PROFILE_USER = empty_profile)

r_bin <- file.path(R.home("bin"), "R")

# `R CMD build` writes the tarball to the working directory
old <- setwd(out)
status <- system2(r_bin, c("CMD", "build", shQuote(src)))
setwd(old)
stopifnot(status == 0L)

tarball <- list.files(out, pattern = "^ageint_.*\\.tar\\.gz$",
                      full.names = TRUE)
tarball <- tarball[which.max(file.mtime(tarball))]

# Check the tarball like CRAN does. Suggested packages that are not installed
# locally must not abort the check.
desc <- read.dcf("DESCRIPTION", fields = "Suggests")[1, 1]
sugg <- trimws(sub("\\(.*$", "", strsplit(desc, ",")[[1]]))
sugg <- sugg[nzchar(sugg)]
if (!all(vapply(sugg, requireNamespace, logical(1), quietly = TRUE))) {
  Sys.setenv("_R_CHECK_FORCE_SUGGESTS_" = "false")
}
old <- setwd(tempdir())  # keep ageint.Rcheck/ out of the repo
status <- system2(r_bin, c("CMD", "check", "--as-cran", shQuote(tarball)))
setwd(old)
stopifnot(status == 0L)

install.packages(tarball, repos = NULL, type = "source")

packageDescription("ageint")
news(package = "ageint")
