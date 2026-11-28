---
paths:
  - "tests/**"
  - "R/**/*.R"
---

# Testing

- Framework: testthat (3rd edition). Files: `tests/testthat/test-<topic>.R`. Run with `devtools::test()`.
- Always set a seed (`set.seed(1)` or the function's `seed =` argument) so tests are deterministic.
- Keep tests fast: sample sizes ≤ 50, `nq` small, no 1000-rep loops. Use `skip_on_cran()` for slow ones.
- Prefer properties over frozen numbers: output length, class (`S7::S7_inherits`), property presence (`@seed`, `@bw`, `@params`),
  `Ai` equal to `shape` for Weibull, reproducibility with the same seed, error on unknown `distribution`.
- Pin a few exact numbers only for the deterministic kernels (`ageint_pdf`, `ageint_cdf`, `ageint_quantiles`) on fixed vectors.
- `tests/testthat/test-golden.R` compares the estimators with numbers recorded by `dev/golden-values.R`
  (`tests/testthat/_fixtures/golden.rds`). Re-record only for an intended numerical change, with a NEWS entry.
- New exported function ⇒ happy-path tests for every argument variant, one `expect_error()` (with message fragment) per validation branch, and the edge cases of the `test-edge-cases` skill. Audit with the `test-audit` skill.
- Do not use `withr` in tests (not in Suggests); error tests must name a message fragment.
- Bivariate code is parked in `dev/experimental/`; do not test it from `tests/`.
