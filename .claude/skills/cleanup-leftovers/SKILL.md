---
name: cleanup-leftovers
description: Check for and clean up leftovers after a coding session in ageint (stray files, debug code, stale docs/NAMESPACE/man, missing NEWS/pkgdown/README entries, temp scripts). Use at the end of a task, before committing, or when asked to "check for leftovers".
---

# Clean up leftovers

Run after a change is working, before `commit-by-topic`. Report findings first; delete only
untracked, clearly generated files yourself, and ask before touching anything tracked.

## 1. Working-tree leftovers

```sh
git status --short --ignored        # untracked (??) and ignored (!!) files
git diff --stat                     # changes you did not intend
```

Typical strays: `Rplots.pdf` (created by `run_examples()`/plots), `*.Rcheck/`, `*.tar.gz`, `.RData`,
`README.html`, scratch scripts, copies of the package. Temporary work belongs in the session scratchpad,
not the repo. Pre-existing user changes (other modified files) are **not** yours: leave them and say so.

## 2. Code leftovers (grep the diff, not the whole repo)

```sh
git diff -U0 | grep -nE '^\+.*(browser\(\)|debug\(|print\(|cat\(|TODO|FIXME|XXX|Sys\.sleep|library\()'
```

`print()`/`cat()` for diagnostics and `library()` inside `R/` are forbidden (`.claude/rules/r-code-style.md`).
Also look for commented-out code, unused helper functions and unused arguments you introduced.

## 3. Generated files in sync

```sh
Rscript --no-init-file -e 'devtools::document()'   # then `git status`: only expected NAMESPACE/man changes
```

- New or renamed export has: roxygen docs, `NAMESPACE` entry, an entry in `_pkgdown.yml` reference
  (otherwise the pkgdown build fails), a row in README (`README.Rmd` and `README.md`), a `NEWS.md` bullet.
- New `Imports`/`Suggests` are in `DESCRIPTION` and actually used (`pkg::fn` or `@importFrom`).
- New top-level non-package file is covered by `.Rbuildignore`.
- Docs/skills that mention changed behaviour (`CLAUDE.md`, `PROJECT_INDEX.md`, `.claude/skills/*`) are updated.

## 4. Verify

```sh
Rscript --no-init-file -e 'devtools::test()'
```

Full check on a copy without `renv/` and `.Rprofile` (see CLAUDE.md pitfalls) when the change is large.

## Report

List what was removed, what was kept on purpose, and what needs the user's decision. Never commit as part of this.
