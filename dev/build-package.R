# Maintainer build script. Run from the repo root in a FRESH R session.
# Output tarballs go to dev/build/ (gitignored); publish releases via git tags.

library(devtools)

document()

dir.create("dev/build", showWarnings = FALSE, recursive = TRUE)
build(path = "dev/build/", quiet = FALSE, binary = FALSE, vignettes = TRUE)

check(quiet = TRUE)

install()

packageDescription("ageint")
news(package = "ageint")
