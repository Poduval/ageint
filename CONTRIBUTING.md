# Contributing to rs

Thanks for helping! 🎉

## Workflow

1.  Fork, branch from `main`.
2.  Edit R code and roxygen comments in `R/` (never hand-edit
    `NAMESPACE` or `man/`), then run `devtools::document()`.
3.  Add or extend tests in `tests/testthat/`, then `devtools::test()`.
4.  Add a bullet to `NEWS.md` for any user-visible change.
5.  If the README changed, edit `README.Rmd` and re-render it
    (`rmarkdown::render("README.Rmd")`).
6.  Run `devtools::check()`; it should finish with 0 errors, 0 warnings,
    0 notes.
7.  Open a pull request.

## Conventions

- Exported functions use the `rs` prefix. The spellings
  `Emperical`/`Kernal` are historical public API and are kept
  deliberately.
- Estimator formulas follow the paper; changes need a reference and a
  test that pins numeric output.
- Simulations must be reproducible: pass or store a `seed`.
- Figures in the README come from `data-raw/readme-figures.R`.

## Bugs

Please open an issue with a minimal reproducible example and
[`sessionInfo()`](https://rdrr.io/r/utils/sessionInfo.html).
