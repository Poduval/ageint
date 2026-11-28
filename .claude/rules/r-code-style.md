---
paths:
  - "R/**/*.R"
---

# R code style (package source)

- Match the existing style: 2-space indent, `<-` assignment, `snake_case` for internals and exports
  (`ageint_` prefix: `ageint_fit`, `ageint_study`). Bivariate variants end in `2`.
- Always call non-base functions with `pkg::fn()` or declare `@importFrom`; never `library()` inside `R/`.
- Use `stopifnot()` / `stop()` with a clear message for argument validation, `message()` for notices
  (scripts wrap runs in `suppressMessages()`), never `print()`/`cat()` for diagnostics.
- Results are S7 classes (`S7::new_class`) with typed properties and a validator; read them with `@`, never
  `$` or `attr()`. A class that is also a user-facing function uses a custom `constructor` ending in
  `new_object(S7_object(), ...)`. Methods on base generics use `method(print, cls) <- ...` and are
  registered by `S7::methods_register()` in `.onLoad`. S7 0.2.0 cannot subset numeric subclasses, so
  vector-like results keep their data in a `values` property.
- Prefer vectorised `t` inputs: estimators must accept a vector of evaluation points.
- The old `rs*` names are gone; renaming any exported function or class property is a breaking change (NEWS, version bump).
- Don't add dependencies lightly: anything used from `R/` must be in `DESCRIPTION` Imports
  (currently S7, VGAM, flexsurv, stats, graphics).
- Preserve estimator formulas exactly (see `.claude/rules/statistical-correctness.md`).
