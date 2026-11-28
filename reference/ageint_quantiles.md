# Equidistant sample quantiles (S7 class)

Returns `nq` equidistant interior quantiles of a sample. These are the
default evaluation points of
[`ageint_fit()`](https://poduval.github.io/ageint/reference/ageint_fit.md).

## Usage

``` r
ageint_quantiles(x, nq = 9)
```

## Arguments

- x:

  Numeric vector (the sample), or an
  [ageint_sample](https://poduval.github.io/ageint/reference/ageint_sample.md).

- nq:

  Number of quantiles (a single whole number, at least 1), default 9
  (the deciles). The probabilities are `1/(nq + 1), ..., nq/(nq + 1)`.

## Value

An object of class `ageint_quantiles`.

## Details

Properties, read with `@`: `values` (the quantiles) and `probs` (the
corresponding probabilities).
[`length()`](https://rdrr.io/r/base/length.html), `[`,
[`as.numeric()`](https://rdrr.io/r/base/numeric.html),
[`print()`](https://rdrr.io/r/base/print.html) and
[`format()`](https://rdrr.io/r/base/format.html) work as for a numeric
vector.

## See also

[`ageint_fit()`](https://poduval.github.io/ageint/reference/ageint_fit.md),
[ageint_sample-methods](https://poduval.github.io/ageint/reference/ageint_sample-methods.md)

## Examples

``` r
q <- ageint_quantiles(iris$Sepal.Length, 4)
q
#> <ageint_quantiles>
#>  20%  40%  60%  80% 
#> 5.00 5.60 6.10 6.52 
q@probs
#> [1] 0.2 0.4 0.6 0.8
```
