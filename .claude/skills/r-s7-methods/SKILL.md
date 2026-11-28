---
name: r-s7-methods
description: Write S7 generics and methods in R packages, including methods for base generics (print, format, plot, as.data.frame, length, `[`), package registration in .onLoad, S3/S4 interop, and roxygen documentation. Use when adding or fixing methods for ageint S7 classes.
---

# S7 generics and methods

Methods live in `R/methods-<class>.R`. `.onLoad` in `R/onload.R` must call `S7::methods_register()` so methods on **external** generics (base, graphics, stats) work after install.

## Methods on existing generics

```r
method(format, ageint_fit) <- function(x, digits = 4, ...) { ... }
method(print,  ageint_fit) <- function(x, ...) { cat(format(x), "\n"); invisible(x) }
method(as.data.frame, ageint_fit) <- function(x, row.names = NULL, optional = FALSE, ...) { ... }
method(length, ageint_sample) <- function(x) length(x@values)
```

- Keep the **generic's formal arguments** exactly (`x`, `row.names`, `optional`, `...`); extra arguments go after them. R CMD check flags mismatches.
- `print` returns `x` invisibly; `plot` returns `x` invisibly; `format` returns character.
- For `[`, `length`, `as.double` etc. on classes extending a base type, test `x[1:2]`, `length(x)`, `as.numeric(x)` explicitly. `as.numeric()` dispatches on the S3 class vector `"ageint::cls"`, so register it with `registerS3method("as.double", "ageint::cls", fn)` in `.onLoad` (see `R/onload.R`).
- Imports for non-base generics: `#' @importFrom graphics plot lines points legend` once near the method.

## New generics

```r
describe <- new_generic("describe", "x")           # dispatch on x
describe <- new_generic("describe", c("x", "y"))   # multiple dispatch
method(describe, ageint_fit) <- function(x, ...) { ... }
method(describe, class_numeric) <- function(x, ...) { ... }
```

- Use `new_generic(name, dispatch_args, fun = function(x, ...) S7_dispatch())` when you need a custom signature.
- Dispatch on unions or base types with `class_numeric`, `class_any`, `NULL`.
- Call the parent method with `super(x, to = parent_cls)` / `S7_data(x)`.
- S4 interop: classes from `setClass` work via `new_S3_class()` / `S7::S4_register()`.

## Documentation

- Group related methods under one Rd page with a bare `@name <class>-methods` + `NULL` block (see top of `R/methods-fit.R`); document each generic argument with `@param`; `@return` for each method; runnable `@examples`.
- Methods are registered, not exported: **no `@export`** on `method<-` calls. New *generics* do get `@export`.
- Never hand-edit `NAMESPACE`/`man/`; run `devtools::document()`.

## Checklist

1. `method()` signature matches the generic; defaults sensible.
2. `devtools::load_all()` then try the method interactively, including after `R CMD INSTALL` (catches missing `methods_register()`).
3. Add tests (skill `r-s7-testing`), NEWS entry, run `devtools::check()`.
