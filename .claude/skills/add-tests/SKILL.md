---
name: add-tests
description: Create or extend testthat tests for rs functions. Use when adding features, fixing bugs, or when asked to increase coverage.
---

# Add tests

Follow `.claude/rules/testing.md`. Existing scaffold: `tests/testthat.R` and `tests/testthat/test-*.R` (distributions, kernels, methods, replicate, golden, onload). Helpers (`print_visible`, `set_prop`) are in `helper-print.R`. For a full review use `test-audit`; for the boundary-case list use `test-edge-cases`.

Checklist per function (all argument variants, every error branch, edge cases):
- Output class/length/properties (`ageint_fit`: `@ln`, `@lk`, `@ai`, `@t`, `@seed`, `@bw`, `@params`, `@nq`);
  check S7 classes with `S7::S7_inherits(x, ageint_fit)`, validator failures with `expect_error()`.
- Determinism: same `seed` ⇒ identical sample/results.
- Closed-form check: Weibull `Ai` equals `shape`; `ageint_cdf` on `seq(0, 10)` is `(floor(t)+1)/11`.
- Errors: unknown `distribution`, invalid `bw_method`/`km_method` (`stopifnot` in `ageint_pdf`), non-`ageint_fit` list to `ageint_study`.
- Keep runtime small; run `devtools::test()` and report pass/fail counts.

Template:

```r
test_that("ageint_fit is reproducible for a fixed seed", {
  a <- suppressMessages(ageint_fit(n = 30, shape = 2, seed = 1))
  b <- suppressMessages(ageint_fit(n = 30, shape = 2, seed = 1))
  expect_equal(a, b)
})
```

`ageint_fit` passes `seed` through `...` to `ageint_simulate`. Compare whole S7 objects with `expect_equal(a, b)`.
