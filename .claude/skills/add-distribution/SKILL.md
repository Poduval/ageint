---
name: add-distribution
description: Add a new lifetime distribution (random generator plus true ageing intensity function) to rsCall and rsKDE. Use when asked to support another distribution such as Weibull-like, Lomax, Burr, etc.
---

# Add a distribution to `rs`

Touch points in `R/distributions.R`:

1. **Generator**: use an existing `r*` function (add the package to `DESCRIPTION` Imports and
   `@importFrom`) or write `rname(n, ...)` like `rinvlomax` (export + roxygen docs).
2. **`rsCall`**: append the name to `distList`, add it to the `distributionFn` `switch`, and add its
   **true ageing intensity** to the `Ai` `switch` as `function(x, <params> = unlist(p)[["<param>"]])`.
   Derive L(x) = -x·f(x) / (S(x)·log S(x)); write the derivation in a code comment and
   cross-check numerically against `-x*f/(S*log(S))` from the density/survival functions.
3. **`rsKDE`**: add the name to the validation vector in `R/kernel-univariate.R` `c("weibull", "gompertz", "makeham", "invlomax")`.
4. Update roxygen text listing distributions (`rsCall`, `rsKDE` `@param distribution`) and add an `@examples` line.
5. Add tests (see `add-tests` skill): sample length, `Ai` against numeric formula, seed reproducibility.
6. `devtools::document()`, then a `NEWS.md` entry ("Added `<name>` distribution in the `rsCall` function.")
   and a version bump.
7. Run a small smoke simulation: `rsKDE(n = 50, <params>, distribution = "<name>")`, check `Lk`/`Ln`
   are finite and roughly track `Ai`.

Pitfall: `rsCall` matches `...` against the RNG's formal names, so parameter names must equal the
generator's argument names.
