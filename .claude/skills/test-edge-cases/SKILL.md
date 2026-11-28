---
name: test-edge-cases
description: Catalogue of edge cases and invariants to test for ageint estimators, simulation, S7 classes, methods, plots and parallel runs. Use when writing or reviewing tests so no boundary condition is skipped; companion to test-audit.
---

# Edge-case catalogue

Apply to each function in scope. Write the **documented** behaviour; if actual behaviour is surprising,
treat as a bug (see `test-audit` step 5), not a fact to pin. Known, intentional behaviours worth pinning
are marked (pin).

## Numeric inputs (`X`, `t`, `n`, `nq`, `bw_value`, `seed`, `reps`, `cores`)

- Empty (`numeric(0)`, `NULL`), length 1, exactly the minimum (`n = 3`), vector where scalar is required.
- `NA`, `NaN`, `Inf`/`-Inf`, wrong type (`"a"`, `TRUE`, list, factor), negative, zero, non-integer
  (`nq = 2.5`, `reps = 2.7`), huge (`nq > n`, `cores` above machine size).
- Lifetimes: zeros, ties, all identical (bandwidth 0 ⇒ error, not hang), unsorted input, negative.
- `t` outside the data: `t <= 0` (kernel `NaN`, empirical `NA`), `t >= max(X)` (empirical `NA`; kernel
  `Inf` at `max(X)` (pin)), `NA` in `t` (no warnings), unsorted `t`, duplicate `t`.
- Method codes: `1`, `2`, `0`, `3`, `1.5`, `NA`, `c(1, 2)`.
- Bandwidth so large nothing is estimable ⇒ all-`NA` `Ln` plus the `CAUTION` message; so small ⇒ zeros.

## Invariants (test as properties)

- Reproducibility: same seed ⇒ identical object; different seed ⇒ different; negative/zero seed legal.
- RNG hygiene: `.Random.seed` identical after `ageint_simulate` / seeded `ageint_replicate`; absent stays
  absent; `seed = NULL` does consume the stream.
- Order invariance: shuffling or reversing the sample, or the order of runs in a study, leaves estimates.
- Scale equivariance: `L(c·t; c·X) = L(t; X)` for `Lk`; bandwidth scales by `c`.
- Cores independence: results identical for `cores = 1` and `> 1`; `cores` is capped at the number of runs.
- Sample/vector equivalence: every estimator gives the same result for an `ageint_sample` and its `@values`.
- Closed forms: Weibull `L = shape`; true `L_X` equals `-t f / (S log S)` from the density/cdf (independent
  oracle); `ageint_cdf` non-decreasing in `[0, 1]`; `ageint_pdf` non-negative, integrates to 1, symmetric.

## Simulation

- Every distribution; missing parameters (message) vs missing parameter with no default (error); unknown
  parameters dropped with message; no valid parameter at all; `distribution` of `NULL`, `NA`, number,
  wrong case, length 2; `n = 0`, `n = 1`, `n < 0`.
- True function at `t = 0`, huge `t`, `numeric(0)`; Gompertz ignores `rate`; Weibull ignores `scale`.

## S7 classes and methods

- Constructor with wrong types; every validator rule by assigning the property (`set_prop` helper) and by
  constructing; valid assignment still works.
- `print`/`plot` return `x` invisibly (`withVisible`), accept `digits`/`...`, restore `par()`; `format`
  returns one string; `[` with negative, logical, zero, out-of-range, empty index; `[[` errors;
  `as.numeric`/`as.double` registered; `length`.
- Plots under `pdf(NULL)` with `expect_silent`: one point, all-`NA`, flat range, `Inf`, custom `ylim`/`main`.
- Empty/one-run study; real-data fits rejected; > 9 positions keep numeric order (`P10` after `P9`).

## Parallel / environment

- `run_jobs`: empty, sequential vs `mclapply` equal, worker error surfaced; skip on Windows/CRAN as needed.
- Optional packages behind `skip_if_not_installed()` (`flexsurv`, `VGAM`, `future.apply`).
- Namespace: exports set, no S7 placeholder objects left, `as.numeric` registrations after `.onLoad`.
