## Release summary

This is the first CRAN submission of `ageint` (version 0.1.0).

## Test environments

* local macOS (aarch64), R 4.5.0
* GitHub Actions (commit 5db64e3): macOS (R release), Windows (R release),
  Ubuntu (R devel, release, oldrel-1)

* win-builder incoming pre-tests (Windows and Debian)

It is pure R code with no compiled code.

## R CMD check results

0 errors | 0 warnings | 2 notes

* "New submission" (first release).
* "Possibly misspelled words in DESCRIPTION": Gompertz, Lomax and Makeham are
  proper names of lifetime distributions and are spelled correctly.

The Debian pre-test also reported "Rd files without \usage" for the
`*-methods` help pages; this is fixed (arguments are now documented in an
"Arguments" section instead of `\arguments`).

## Notes for the reviewers

* The package implements the estimators described in
  <doi:10.17713/ajs.v52i5.1497>, cited in the Description field and in
  `inst/CITATION`.
