---
name: r-s7-classes
description: Design and write S7 classes in R packages (new_class, properties, constructors, validators, inheritance, computed properties). Use when adding or changing an S7 result class, e.g. under R/class-*.R.
---

# S7 classes

Package uses `@import S7` (see `R/ageint-package.R`), so write `new_class`, `new_object`, `S7_object`, `class_numeric`, `method` unqualified. One class per `R/class-<name>.R`; the class object shares the name of its user-facing function (`ageint_fit`).

## Anatomy

```r
#' Title
#' @param ... constructor args documented here (roxygen documents the class object)
#' @return An object of class `ageint_thing`.
#' @export
ageint_thing <- new_class(
  "ageint_thing",
  properties = list(
    x   = class_numeric,
    nq  = NULL | class_numeric,          # optional property
    tag = new_property(class_character, default = "none")),
  constructor = function(x, tag = "none") {
    # validate/compute inputs here, then:
    new_object(S7_object(), x = x, tag = tag)
  },
  validator = function(self) {
    if (length(self@tag) != 1L) return("@tag must be a single string")
    NULL                                  # NULL = valid
  })
```

## Rules

- Properties are typed: use `class_numeric`, `class_character`, `class_function`, `class_list`, `class_data.frame`, unions with `|`. Prefer the narrowest type that fits.
- Constructor does the work (checking, estimating, simulating), then calls `new_object(S7_object(), ...)` exactly once with every property. Use `stop(..., call. = FALSE)` for user errors, `message()` for notes.
- Validator checks **cross-property invariants** (equal lengths, scalar bandwidth, allowed values). It returns `NULL` or a character vector of problems; do not repeat type checks the property types already do. It runs on construction and on every `@<-` assignment (`validate(obj)` to run it manually).
- Strip stray attributes before storing (`attributes(x) <- NULL`) so `expect_equal` and printing stay clean.
- Missing values for optional slots: use a typed sentinel (`NA_real_`, `numeric(0)`, `NA_character_`) or a `NULL | type` property, and document which.
- Read with `obj@prop`; set with `obj@prop <- v` (re-validates). Never use `attr()`/`$` on S7 objects. Use `S7_inherits(x, cls)` for checks, `S7_data()` for the base data of classes extending a base type.
- Computed/derived values: `new_property(getter = function(self) ...)` (optionally `setter`) instead of storing redundant state.
- Inheritance: `new_class("child", parent = parent_cls, properties = ...)`; constructor calls `new_object(parent(...), ...)`. Avoid deep hierarchies; prefer composition for this package.
- Extending a base type (`parent = class_double`) is how `ageint_sample` / `ageint_quantiles` can behave like vectors; remember `as.numeric()` then needs the `as.double` S3 registration in `R/onload.R`.
- Abstract classes: `new_class("base", abstract = TRUE)`.

## Checklist

1. Create `R/class-<name>.R`; keep `Collate` ordering in mind if a class extends another (`@include class-parent.R` in roxygen).
2. Add roxygen with `@export`; run `devtools::document()`.
3. Write methods in `R/methods-<name>.R` (skill `r-s7-methods`) and tests (skill `r-s7-testing`).
4. Add a `NEWS.md` entry for user-visible classes.
