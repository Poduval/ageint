---
name: export-bivariate
description: Finish and ship the bivariate estimator (rsKDE2 and friends): fix known defects, add MDBED import, document, test. Use when asked to complete or release bivariate support.
---

# Finish bivariate support

State at indexing time: code in `R/kernel-bivariate.R`, exercised only through
`data-raw/simulations/Test-Rasin-bivariate-case.R`; specs in `dev/specs/02-Add-bivariate-cases/*.png`.

Work list (verify each defect first, as they were spotted by reading, not by running):
1. Add `MDBED` to `DESCRIPTION` Imports (code calls `MDBED::rBED`).
2. `rsKDE2` passes `bw_value` to `rsEmpericalDensity2`, whose argument is `bw_values` (a `list(hi, hj)`).
3. `rsKDE2` reads `XY$x`, `XY$y` from `ageint_simulate(...)` output; check what `MDBED::rBED` returns and that attributes
   (`params`, `Ai`, `seed`) survive. `Ai` is `1` for `biExponential` (a constant, not a function).
4. `rsKDE2` validates `stopifnot(length(Ln) == length(Lk))` on lists and compares `attr(Lk, "bw")` while
   `Lk` is a list with `$bw`; likely never meaningful.
5. `summary.rsExtract2(x, round_to)` and print methods need generic-compatible signatures.
6. Run `devtools::document()`, add tests (`skip_if_not_installed("MDBED")`), NEWS entry, version bump.
7. Smoke test: `rsKDE2(n = 30, Betax = 1, Betay = 2, nq = 2)` and `rsExtract2(lapply(rep(30, 3), rsKDE2, ...))`.
