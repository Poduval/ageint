---
name: r-s7-testing
description: Test S7 classes, validators and methods with testthat 3 (construction, property access, validator errors, dispatch, printing snapshots, golden values). Use when writing or reviewing tests for S7 objects in this package.
---

# Testing S7 code

Follow `.claude/rules/testing.md` and the `r-testthat` skill; this adds S7-specific checks. Tests go in `tests/testthat/test-<class>.R`.

## What to cover per class

```r
test_that("ageint_fit constructs with consistent properties", {
  r <- suppressMessages(ageint_fit(n = 30, shape = 2, seed = 1))
  expect_true(S7::S7_inherits(r, ageint_fit))
  expect_length(r@lk, length(r@t))
  expect_true(r@bw > 0)
})

test_that("validator rejects inconsistent properties", {
  r <- suppressMessages(ageint_fit(n = 30, shape = 2, seed = 1))
  expect_error(S7::`prop<-`(r, "bw", -1), "positive")   # or r@bw <- -1 inside expect_error
  expect_error(ageint_fit(n = 30, distribution = "nope"))
})

test_that("results are reproducible", {
  expect_equal(suppressMessages(ageint_fit(n = 30, shape = 2, seed = 1)),
               suppressMessages(ageint_fit(n = 30, shape = 2, seed = 1)))
})
```

- **Construction**: class, property types/lengths, defaults.
- **Validator**: one `expect_error(<assignment or constructor>, "<message fragment>")` per rule; assignment `obj@p <- v` re-validates.
- **Methods**: each registered method (`print`, `format`, `summary`, `as.data.frame`, `length`, `[`, `as.numeric`, `plot`) returns the right type; `plot` and `print` return `x` invisibly (`expect_invisible`). Run methods through the public generic, not internals.
- **Printing**: `expect_snapshot(print(x))` for stable output; round numbers via `digits`.
- **Plot**: call under `pdf(NULL)` / `withr::with_pdf(NULL, ...)`; assert no error.
- **Golden values**: for seeded simulations compare against stored numbers with a `tolerance`.
- **Installed-package behaviour**: methods on external generics need `methods_register()`; check with `R CMD check` (or `Rscript --no-init-file -e 'library(ageint); print(...)'`) not just `load_all()`.
- Keep runtime small (small `n`, small `m`); run `devtools::test()` and report pass/fail counts.
