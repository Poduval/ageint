---
name: add-distribution
description: Add a new lifetime distribution (random generator plus true ageing intensity function) to ageint_simulate and ageint_fit. Use when asked to support another distribution such as Weibull-like, Lomax, Burr, etc.
---

# Add a distribution to `ageint`

Touch points in `R/distributions.R` and `R/class-sample.R`:

1. **Generator**: use an existing `r*` function (add the package to `DESCRIPTION` Imports and
   `@importFrom`) or write `rname(n, ...)` like `rinvlomax` (export + roxygen docs).
2. **`ageint_simulate`**: add it to the `distribution_fn` `switch`, and add its
   **true ageing intensity** to the `Ai` `switch` as a closure over the parameters (see `par()` helper).
   Derive L(x) = -x·f(x) / (S(x)·log S(x)); write the derivation in a code comment and
   cross-check numerically against `-x*f/(S*log(S))` from the density/survival functions.
3. **Allowed names**: append the name to `.distributions` in `R/class-sample.R`; `check_distribution()` (used by
   `ageint_simulate` and `ageint_fit`) and the `ageint_sample` / `ageint_fit` validators read it.
4. Update roxygen text listing distributions (`ageint_simulate`, `ageint_fit` `@param distribution`) and add an `@examples` line.
5. Add tests (see `add-tests` skill): sample length, `Ai` against numeric formula, seed reproducibility.
6. `devtools::document()`, then a `NEWS.md` entry ("Added `<name>` distribution in the `ageint_simulate` function.")
   and a version bump.
7. Re-record nothing: `test-golden.R` must still pass. Run a small smoke simulation: `ageint_fit(n = 50, <params>, distribution = "<name>")`, check `@lk`/`@ln`
   are finite and roughly track `Ai`.

Pitfall: `ageint_simulate` matches `...` against the RNG's formal names, so parameter names must equal the
generator's argument names.
