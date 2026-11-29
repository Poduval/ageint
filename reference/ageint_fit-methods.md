# Methods for ageint_fit objects

[`print()`](https://rdrr.io/r/base/print.html) shows a compact table of
the estimates, [`format()`](https://rdrr.io/r/base/format.html) returns
a one-line description, and
[`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html) coerces
to a data frame with columns `t`, `Ln`, `Lk`, `Ai` (handy for custom
plots). [`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws
the empirical (\\L_n\\) and kernel (\\L_k\\) estimates against `t`,
together with the true ageing intensity function when it is known.

## Value

[`print()`](https://rdrr.io/r/base/print.html) and
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) return `x`
invisibly, [`format()`](https://rdrr.io/r/base/format.html) a character
string and
[`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html) a data
frame.

## Arguments

- `x`:

  An
  [ageint_fit](https://poduval.github.io/ageint/reference/ageint_fit.md)
  object.

- `digits`:

  Number of significant digits shown (default 4).

- `ylim`:

  Optional y-axis limits; by default chosen robustly from the finite
  estimates.

- `legend`:

  Logical; draw a legend? Default `TRUE`.

- `row.names`, `optional`:

  Ignored; present for compatibility with the
  [`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html)
  generic.

- `...`:

  Further arguments passed to
  [`print()`](https://rdrr.io/r/base/print.html) (`print`) or
  [`graphics::plot()`](https://rdrr.io/r/graphics/plot.default.html)
  (`plot`, which overrides the default axis labels and limits); ignored
  by the others.

## See also

[`ageint_fit()`](https://poduval.github.io/ageint/reference/ageint_fit.md)

## Examples

``` r
r <- ageint_fit(n = 50, shape = 2, seed = 3)
#> Following parameters are missing, set to default --> scale
r
#> <ageint_fit> ageing intensity estimates (bandwidth = 0.1919)
#>   distribution: weibull, seed: 3
#>       t    Ln    Lk Ai
#>  0.4593 3.744 2.172  2
#>  0.5801 3.387 2.202  2
#>  0.7318 4.272 2.195  2
#>  0.7811 1.328 2.394  2
#>  0.9547 1.623 2.216  2
#>  1.0640 3.200 2.365  2
#>  1.1530 2.661 2.698  2
#>  1.2770 2.947 2.977  2
#>  1.4470 2.191 3.302  2
head(as.data.frame(r))
#>           t       Ln       Lk Ai
#> 1 0.4593453 3.744273 2.172137  2
#> 2 0.5800951 3.386569 2.201965  2
#> 3 0.7318151 4.272304 2.194762  2
#> 4 0.7810849 1.327943 2.393866  2
#> 5 0.9546909 1.623095 2.216442  2
#> 6 1.0642085 3.200121 2.365385  2
plot(r)
```
