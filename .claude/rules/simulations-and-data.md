---
paths:
  - "data-raw/simulations/**"
  - "dev/specs/**"
---

# Simulation scripts and data files

- `data-raw/simulations/*.R` are manual research scripts (large Monte Carlo runs, thesis figures). They are not
  testthat tests. Put automated tests in `tests/testthat/`.
- Full runs are 1000 replications × n ∈ {30, 50, 100}; when verifying, shrink `m`/replications and say so.
- Reproducibility: `ageint_fit` stores `seed` as an attribute; re-run with `mapply(ageint_fit, n = ..., seed = ...)`
  (pattern in `Test-Rakesh_2021-08-28.R`).
- `data-raw/results/*.RData` are saved results of past runs (~1.1 MB each, gitignored). Don't delete, overwrite, or regenerate them
  without asking, and do not commit them.
- Plot scripts depend on tidyverse/ggplot2 versions of the time. Don't refactor figures that are already
  in the thesis ("Thesis" / "Final Plots" commits) unless asked.
- Scripts use `devtools::load_all()` and repo-root-relative paths; run them from the repo root.
- `dev/specs/` are reference material: read, don't modify.
