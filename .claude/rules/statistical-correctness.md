---
paths:
  - "R/**/*.R"
  - "tests/**"
---

# Statistical correctness

The package implements published estimators; the paper is `dev/paper/Estimating AI function.pdf`
and formula screenshots are in `dev/specs/`.

- **Ageing intensity function** L_X(t) = t·h(t)/H(t) = -t·f(t) / (S(t)·log S(t)), where h is the
  hazard and H the cumulative hazard.
- **Lk (kernel)**: kernel density `ageint_pdf` + empirical CDF `ageint_cdf`; H(t) by numerical integration of h.
- **Ln (empirical)**: interval counts of width `h` (bandwidth). `Ln = -t(Ns1 - Ns2) / (Ns1 · h · log(Ns1/n))`.
- **True value (`Ai`)** is a closed form per distribution inside `ageint_simulate`; weibull → constant `shape`.
- Do not change a formula, bandwidth rule, kernel, or integration bounds without citing the paper section
  and adding a test that pins numeric output (fixed `seed`).
- Expected sanity checks: Weibull(shape = k) gives L(t) = k for all t; Lk/Ln should be near `Ai` for large n;
  `NA`/`Inf` at extreme quantiles is expected (handled with `is.finite`/`na.rm`), do not "fix" by dropping them silently.
- Both estimators must use the same bandwidth when `bw_value = NULL` (enforced by `stopifnot` in `ageint_fit`).
- Floating-point comparisons in tests use `expect_equal(tolerance = ...)`, never `==`.
- Bias = mean(Ai − estimate); MSE = mean((Ai − estimate)²); RE = MSE_Ln / MSE_Lk. Keep that sign convention.
