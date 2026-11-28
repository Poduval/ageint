---
name: test-audit
description: Audit the ageint test suite for completeness and quality - a per-function call matrix, covr coverage, weak-assertion and flakiness checks, and a mutation spot-check - then close the gaps. Use when asked to review or "thoroughly test" the package, after adding or changing an exported function, and before a release.
---

# Test audit

Goal: every exported function and every S7 method is exercised through **all argument variants, all
error branches and the edge cases** in `test-edge-cases`, with assertions that would fail if the code
were wrong. Follow `.claude/rules/testing.md`; use `add-tests`, `r-testthat`, `r-s7-testing` to write them.

## 1. Build the call matrix

List exports (`getNamespaceExports("ageint")`) and S7 methods (`R/methods-*.R`). For each function write
down, then check against `tests/testthat/`:

| Dimension | Ask |
|:--|:--|
| Happy path | each argument value / code (`bw_method` 1 and 2, `km_method` 1 and 2, every `distribution`, `nq` number and `NULL`, `input` vs simulated, `study` TRUE/FALSE, `backend`) |
| Every `stop()`/`stopifnot()` | one `expect_error()` with a message fragment per validation branch |
| Every message | `expect_message()` (or deliberately silenced) |
| Inputs of other shapes | `ageint_sample` object vs plain vector, named list, empty, length 1 |
| Outputs | class, length, names, attributes (`bw`), visibility of `print`/`plot` return |
| Invariants | see `test-edge-cases` (reproducibility, RNG restore, order and scale invariance) |
| S7 | constructor, each validator rule via property assignment, each method |

A function with a column left empty is a gap: write the test.

## 2. Measure coverage

```sh
Rscript -e 'cv <- covr::package_coverage(); print(cv); d <- covr::zero_coverage(cv); d$value <- NULL; print(as.data.frame(d[, c("filename","line")]))'
```

(`print(d)` fails on the `value` column; drop it as above.) Expected residue, not gaps: S7 class bodies
and validators (`class-*.R`) and `.onLoad` report 0% (covr cannot instrument them); the Windows cluster
branch and `future` backend in `replicate.R` need other platforms/packages. Anything else uncovered is a
gap. Target: every other line covered; do not chase 100% with assertion-free calls.

## 3. Check assertion quality

- Reject tautologies (`expect_equal(x, x)`), tests that only check "no error" where a value is known, and
  `expect_true(is.numeric(...))` when the number is computable by hand.
- Prefer an independent oracle (hand computation, closed form, numerical definition, a second route
  through the API) over frozen numbers; pin numbers only via `test-golden.R`.
- Error tests must name a message fragment, else any error passes.
- Loops over cases need `info =` so a failure says which case.
- No dependency on suggested packages without `skip_if_not_installed()`; no `withr` (not in Suggests).
- Deterministic: seed everything, never compare wall time, skip heavy parallel tests on CRAN.

## 4. Mutation spot-check

Pick 3 to 5 conditions in the changed code (`<` to `<=`, drop an `is.na` guard, swap `Ln`/`Lk`, change a
default), apply each in a scratch copy, run `devtools::test()`; a mutant that survives means a missing
assertion. Revert every mutation (`git diff` must show only intended changes).

## 5. Probe for defects

Run unusual inputs from `test-edge-cases` ad hoc in a scratch script. A surprising result (obscure error,
silent `NaN`, recycling warning, contract in the docs not honoured) is a bug: fix it minimally, add a
`NEWS.md` bullet, and a regression test; do not just pin the broken output.

## 6. Finish

`devtools::test()` all green with 0 warnings, report pass/skip counts and coverage before/after, then
`lint-r-code` on `tests/`, and `cleanup-leftovers`. Commit through `commit-by-topic` only when asked.
