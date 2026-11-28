---
name: lint-r-code
description: Cross-check R code formatting and style in ageint with lintr (and styler as a dry run) against the project's .lintr and the rules in .claude/rules/r-code-style.md. Use after editing files in R/ or tests/, before committing, or when asked to lint or check formatting.
---

# Lint R code

Config: `.lintr` (80-char lines, `object_name_linter` off, `data-raw`, `dev/specs`, `renv` excluded);
editor rules: `.editorconfig` (2 spaces, LF, final newline). Style rules: `.claude/rules/r-code-style.md`.

## Steps

1. Lint only what you changed (fast, avoids noise from old code):

   ```sh
   files=$(git ls-files -m -o --exclude-standard -- 'R/*.R' 'tests/testthat/*.R')
   FILES="$files" Rscript --no-init-file -e 'for (f in strsplit(Sys.getenv("FILES"), "[[:space:]]+")[[1]]) print(lintr::lint(f))'
   ```

2. Whole package, summarised by linter:

   ```sh
   Rscript --no-init-file -e 'l <- lintr::lint_package(); print(table(vapply(l, function(x) x$linter, "")))'
   ```

   Baseline when this skill was written: 166 lints (mostly `indentation_linter` on hanging-indent S7/roxygen
   code, `line_length_linter`, `semicolon_linter`). **New code must add no new lints**; do not mass-fix the
   baseline in an unrelated change. If asked to clean it up, do it as its own commit (`style:` topic).

3. Dry-run the formatter, never apply it blindly:

   ```sh
   Rscript --no-init-file -e 'styler::style_file("R/replicate.R", dry = "on")'   # reports what would change
   ```

   Apply `styler` to a file only if the user asks; it rewrites existing layout (e.g. hanging indents).

4. Whitespace checks the linters miss: no trailing whitespace, file ends with a newline, no tabs
   (`git diff --check`).

5. Fix real findings by hand with minimal diffs, then re-run `devtools::test()`. A formatting change must
   never alter numeric output (estimator formulas are pinned by `tests/testthat/test-golden.R`).

## Report

Number of lints before/after for the touched files, which were fixed, which were left (and why).
