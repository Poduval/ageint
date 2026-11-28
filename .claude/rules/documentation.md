---
paths:
  - "R/**/*.R"
  - "man/**"
  - "NAMESPACE"
  - "NEWS.md"
  - "DESCRIPTION"
---

# Documentation and metadata

- roxygen2 with markdown (`Roxygen: list(markdown = TRUE)`). Every exported function needs: title,
  `@description`, `@param` for each argument, `@return`/`@returns`, runnable `@examples`, `@export`,
  and `@importFrom` for each external function.
- `NAMESPACE` and `man/*.Rd` are generated. Never edit by hand; run `devtools::document()` and commit the diff.
- S7 methods on base generics (`print`, `summary`, `plot`, ...) must keep the generic's signature, i.e. include `...`.
  Document them with a `NULL` topic block (`@name <class>-methods`) above the `method(...) <-` assignments.
- Fill in the empty bandwidth text ("1: , 2:") when touching those docs: method 1 is the normal-reference
  rule `1.06 * sd * n^(-1/5)`, method 2 is Silverman `0.9 * min(sd, IQR/1.34) * n^(-1/5)`.
- Every user-visible change adds a bullet to `NEWS.md` under a new top heading
  `# Changes in version X.Y.Z`, in the existing past-tense style ("Added `x` ...").
- Version bumps change `DESCRIPTION` `Version` and `Date` together. Pre-1.0 patch increments are the norm.
- Keep README "Installation"/"Contents" in sync with exported functionality.
