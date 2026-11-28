## Release summary

This is the first CRAN submission of `ageint` (version 0.1.0).

## Test environments

* local macOS (aarch64), R 4.5.0
* GitHub Actions (commit 5db64e3): macOS (R release), Windows (R release),
  Ubuntu (R devel, release, oldrel-1)

Windows and R-devel were tested on GitHub Actions; the package was not
submitted to win-builder. It is pure R code with no compiled code.

## R CMD check results

0 errors | 0 warnings | 1 note

* "New submission" (first release).

## Notes for the reviewers

* The package implements the estimators described in
  <doi:10.17713/ajs.v52i5.1497>, cited in the Description field and in
  `inst/CITATION`.
