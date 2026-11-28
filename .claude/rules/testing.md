---
paths:
  - "tests/**"
  - "R/**/*.R"
---

# Testing

- Framework: testthat (3rd edition). Files: `tests/testthat/test-<topic>.R`. Run with `devtools::test()`.
- Always set a seed (`set.seed(1)` or the function's `seed =` argument) so tests are deterministic.
- Keep tests fast: sample sizes ≤ 50, `nq` small, no 1000-rep loops. Use `skip_on_cran()` for slow ones.
- Prefer properties over frozen numbers: output length, class, attribute presence (`seed`, `bw`, `params`),
  `Ai` equal to `shape` for Weibull, reproducibility with the same seed, error on unknown `distribution`.
- Pin a few exact numbers only for the deterministic kernels (`rsPDF`, `rsCDF`, `rsQuantiles`) on fixed vectors.
- New exported function ⇒ at least one happy-path test and one invalid-input test.
- Bivariate code is parked in `dev/experimental/`; do not test it from `tests/`.
