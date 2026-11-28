---
name: run-simulation-study
description: Run or adapt a Monte Carlo study of the Ln/Lk estimators (bias, MSE, relative efficiency) following the patterns in data-raw/simulations. Use for new simulation scenarios, sanity runs, or reproducing thesis tables.
---

# Run a simulation study

Reference scripts: `data-raw/simulations/Test-Rasin.R` (full study), `data-raw/simulations/Test-Rakesh_2021-08-28.R` (small, seed-reproducible),
`data-raw/simulations/Test-Rasin-bivariate-case.R` (bivariate).

Pattern:

```r
devtools::load_all()
sample_size <- rep(c(30, 50, 100), each = m)        # m = 1000 for thesis; use 10-20 to verify
# preferred: ageint_replicate() seeds every run and can use several cores
res <- ageint_replicate(n = c(30, 50, 100), reps = m, shape = 2, scale = 2,
         bw_value = 1.5, seed = 1, cores = 4, study = TRUE)   # named list of studies
lapply(res, summary)                                   # bias (MSE) for Ln and Lk, plus RE
# plain loop alternative:
r <- suppressMessages(lapply(sample_size, ageint_fit,
       shape = 2, scale = 2, bw_value = 1.5, distribution = "weibull"))
res <- ageint_study(r); summary(res)
# reproduce exactly:
seed <- vapply(r, function(x) x@seed, numeric(1))
r2 <- mapply(ageint_fit, n = sample_size, seed = seed,
             MoreArgs = list(shape = 2, scale = 2, bw_value = 1.5), SIMPLIFY = FALSE)
```

Notes:
- `ageint_study` needs one sample size per call; split by size first (see `Test-Rasin.R` grouping by name `n=`).
- `bw_value` should be chosen per distribution (thesis values: weibull 0.2, gompertz/makeham 0.075 in `Test-Rasin.R`).
  `NA` results from `Ln` mean the bandwidth is unsuitable, and `ageint_fit` prints a CAUTION message.
- Time budget: 1000 reps × 3 sizes is slow. Start with `m = 10`, report timing, then scale up with the user's OK.
- Save results to the scratchpad or an explicitly requested path. Do not overwrite `data-raw/results/*.RData` (gitignored).
- Bivariate: `rsKDE2(n, Betax, Betay, rho, nq)`, requires `MDBED`; unexported, so use `devtools::load_all()`.
- Report both estimators' bias and MSE and the RE; state seeds, `m`, and bandwidths used.
