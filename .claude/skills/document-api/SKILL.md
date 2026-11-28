---
name: document-api
description: Write or fix roxygen2 documentation, NAMESPACE exports and NEWS entries for rs functions. Use when adding/changing exported functions or when man/ and NAMESPACE are out of sync with R/.
---

# Document the API

1. Compare exported functions in `R/*.R` (`@export`) with `NAMESPACE` and `man/`. Currently the bivariate set
   (`rsPDF2`, `rsEmpericalKernal2`, `rsEmpericalDensity2`, `rsKDE2`, `rsExtract2`, print/summary methods) and
   `rBED2` have roxygen blocks but no generated output; `devtools::document()` should resolve that.
2. Each block: title line, `@description`, every `@param`, `@return`, `@examples` (must run quickly),
   `@export`, `@importFrom pkg fn`.
3. S3 methods: signature `function(x, ...)`; add `@param ... ignored` / `@method` as needed.
4. Complete placeholder text, e.g. `bw_method ... 1: , 2:` → describe both rules; fix `@param bw_values` vs
   `bw_value` mismatch in `rsEmpericalDensity2`.
5. Run `devtools::document()` and `devtools::run_examples()`; review the generated diff.
6. Add a `NEWS.md` bullet. Never hand-edit `NAMESPACE` or `man/`.
