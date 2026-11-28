# Run many ageing intensity simulations, optionally in parallel

Repeats
[`ageint_fit()`](https://poduval.github.io/ageint/reference/ageint_fit.md)
on freshly simulated samples and returns the runs, or directly their
[`ageint_study()`](https://poduval.github.io/ageint/reference/ageint_study.md)
summary (bias, mean squared error and relative efficiency). The runs are
independent, so they can be spread over several processes with `cores`.
Results do not depend on the number of cores: every run gets its own
seed, derived from `seed`.

## Usage

``` r
ageint_replicate(
  n,
  reps = 100,
  ...,
  cores = 1L,
  seed = NULL,
  study = FALSE,
  backend = c("parallel", "future")
)
```

## Arguments

- n:

  Sample size(s). A vector runs `reps` replications for each size and
  returns a named list (`"n=30"`, ...).

- reps:

  Number of replications per sample size (default 100).

- ...:

  Distribution parameters and arguments of
  [`ageint_fit()`](https://poduval.github.io/ageint/reference/ageint_fit.md)
  (`distribution`, `bw_method`, `bw_value`, `km_method`, `nq`). `seed`
  and `input` are not allowed here (use `seed` below; real data has no
  true function to summarise).

- cores:

  Number of processes (default 1, sequential). Capped at the number of
  available cores and at the number of runs.

- seed:

  Optional master seed making the whole study reproducible; the RNG
  state of the session is then left untouched. If `NULL` (default) the
  master seed is drawn from the session's RNG.

- study:

  If `TRUE`, return
  [`ageint_study()`](https://poduval.github.io/ageint/reference/ageint_study.md)
  objects instead of the lists of fits.

- backend:

  `"parallel"` (default, base R) or `"future"` (needs the suggested
  package `future.apply`).

## Value

A list of
[ageint_fit](https://poduval.github.io/ageint/reference/ageint_fit.md)
objects (or an
[ageint_study](https://poduval.github.io/ageint/reference/ageint_study.md)
if `study = TRUE`); for several sample sizes a named list of these.

## Details

The kernel estimator dominates the run time, so the speed-up is close to
linear in `cores` for studies with many replications. With `cores > 1`
the work is forked on macOS and Linux
([`parallel::mclapply()`](https://rdrr.io/r/parallel/mclapply.html)) and
sent to a socket cluster on Windows; the package must be installed
there. With `backend = "future"` the runs are dispatched with
[`future.apply::future_lapply()`](https://future.apply.futureverse.org/reference/future_lapply.html)
and follow the user's
[`future::plan()`](https://future.futureverse.org/reference/plan.html);
`cores` is then ignored.

Messages of the individual runs are suppressed, except those of the
first run (for example about distribution parameters set to their
defaults).

## See also

[`ageint_fit()`](https://poduval.github.io/ageint/reference/ageint_fit.md),
[`ageint_study()`](https://poduval.github.io/ageint/reference/ageint_study.md)

## Examples

``` r
runs <- ageint_replicate(n = 30, reps = 5, shape = 2, seed = 1)
#> Following parameters are missing, set to default --> scale
length(runs)
#> [1] 5
summary(ageint_study(runs))
#>   position              empirical                 kernel       RE
#> 1       P1 -1.879e+00 (8.099e+00)  3.615e-01 (1.435e-01) 5.64e+01
#> 2       P2 -1.526e+00 (4.664e+00)  1.608e-01 (4.848e-02) 9.62e+01
#> 3       P3 -1.760e+00 (5.510e+00)  4.293e-03 (6.926e-02) 7.96e+01
#> 4       P4 -7.487e-01 (1.565e+00) -1.561e-01 (1.397e-01) 1.12e+01
#> 5       P5 -5.868e-01 (2.062e+00) -3.293e-01 (2.871e-01) 7.18e+00
#> 6       P6 -1.411e+00 (2.633e+00) -4.620e-01 (4.169e-01) 6.32e+00
#> 7       P7 -1.652e+00 (3.431e+00) -7.753e-01 (7.472e-01) 4.59e+00
#> 8       P8 -1.705e+00 (3.966e+00) -1.372e+00 (2.272e+00) 1.75e+00
#> 9       P9 -2.930e-01 (2.590e+00) -2.073e+00 (5.855e+00) 4.42e-01

# Straight to the summary, one study per sample size
res <- ageint_replicate(n = c(20, 40), reps = 4, shape = 2, seed = 1,
                        study = TRUE)
#> Following parameters are missing, set to default --> scale
names(res)
#> [1] "n=20" "n=40"
```
