# Package name suggestions

The current name `rs` is only two letters, so it is hard to search for. It is also the initials of the
thesis author, not the topic. The package estimates the ageing intensity function L_X(t).

**Decision (2026-11-28): the package is now named `ageint`** (`available::available("ageint")` confirmed it is free). The GitHub repo is `Poduval/ageint`. Function names keep the `rs` prefix.

## Recommended: `ageint`

- Short, easy to type, and says what the package does (ageing intensity).
- Probably unclaimed on CRAN. Not yet verified.
- The function prefix could change from `rs` to `ai`, e.g. `aiKDE()` and `aiCall()`. Another option is
  `lx`, after the estimator L_X.

## Alternatives

| Name | Idea |
|---|---|
| `ageingKDE` | Descriptive. States the method and the target, and is easy to find. |
| `intensage` | Inverted form. More distinctive and still readable. |
| `senescer` | From "senescence". Memorable, but says less about the method. |
| `lifeintensity` | Broader. Would also cover other reliability functions later. |
| `agingfun` | Plain and searchable. Easy to confuse with other ageing or demography packages. |

## Before choosing

- Run `available::available("ageint")` and search CRAN and Bioconductor. CRAN treats package names as
  case-insensitive for uniqueness.

## What a rename touches

- `Package:` in `DESCRIPTION`
- The `rs`-prefixed exports, plus docs and README
- `dev/build-package.R`
- The CI workflow
- The `.Rproj` file
- The repo folder name

Per CLAUDE.md, renaming exports is a breaking change. It needs a version bump and a `NEWS.md` entry.
Keep the old `rs*` names as deprecated aliases for a release (see the `r-lifecycle` skill).
