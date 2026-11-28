---
paths:
  - "R/**/*.R"
---

# R code style (package source)

- Match the existing style: 2-space indent, `<-` assignment, `snake_case` for internals, `rs` prefix +
  camelCase for exports (`rsKDE`, `rsExtract`). Bivariate variants end in `2`.
- Always call non-base functions with `pkg::fn()` or declare `@importFrom`; never `library()` inside `R/`.
- Use `stopifnot()` / `stop()` with a clear message for argument validation, `message()` for notices
  (scripts wrap runs in `suppressMessages()`), never `print()`/`cat()` for diagnostics.
- Results are S3 objects: `structure(value, attr = ..., class = "rsXxx")`; metadata goes in attributes.
- Prefer vectorised `t` inputs: estimators must accept a vector of evaluation points.
- Legacy spellings `Emperical`, `Kernal` are public API. Do not rename without a breaking-change decision.
- Don't add dependencies lightly: anything used from `R/` must be in `DESCRIPTION` Imports
  (currently VGAM, flexsurv, stats, graphics).
- Preserve estimator formulas exactly (see `.claude/rules/statistical-correctness.md`).
