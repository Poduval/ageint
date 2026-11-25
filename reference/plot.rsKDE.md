# Plot ageing intensity estimates

Plots the empirical (\\L_n\\) and kernel (\\L_k\\) estimates against
`t`, together with the true ageing intensity function when it is known.

## Usage

``` r
# S3 method for class 'rsKDE'
plot(x, ylim = NULL, legend = TRUE, ...)
```

## Arguments

- x:

  An
  [`rsKDE()`](https://poduval.github.io/r-package.rs/reference/rsKDE.md)
  object.

- ylim:

  Optional y-axis limits; by default chosen robustly from the finite
  estimates.

- legend:

  Logical; draw a legend?

- ...:

  Further arguments passed to
  [`graphics::plot()`](https://rdrr.io/r/graphics/plot.default.html).

## Value

`x`, invisibly.

## Examples

``` r
plot(rsKDE(n = 50, shape = 2, seed = 3))
#> Following parameters are missing, set to default --> scale
```
