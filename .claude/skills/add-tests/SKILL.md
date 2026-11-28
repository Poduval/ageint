---
name: add-tests
description: Create or extend testthat tests for rs functions. Use when adding features, fixing bugs, or when asked to increase coverage.
---

# Add tests

Follow `.claude/rules/testing.md`. Existing scaffold: `tests/testthat.R`, `tests/testthat/test-univariate.R`.

Checklist per function:
- Output class/length/attributes (`rsKDE`: `Ln`, `Lk`, `Ai`; attrs `seed`, `bw`, `params`, `nq`).
- Determinism: same `seed` ⇒ identical sample/results.
- Closed-form check: Weibull `Ai` equals `shape`; `rsCDF` on `seq(0, 10)` is `(floor(t)+1)/11`.
- Errors: unknown `distribution`, invalid `bw_method`/`km_method` (`stopifnot` in `rsPDF`), non-`rsKDE` list to `rsExtract`.
- Keep runtime small; run `devtools::test()` and report pass/fail counts.

Template:

```r
test_that("rsKDE is reproducible for a fixed seed", {
  a <- suppressMessages(rsKDE(n = 30, shape = 2, seed = 1))
  b <- suppressMessages(rsKDE(n = 30, shape = 2, seed = 1))
  expect_equal(a, b)
})
```

Note `rsKDE` does not forward `seed` explicitly, but passes it through `...` to `rsCall`; verify the
call works before relying on it.
