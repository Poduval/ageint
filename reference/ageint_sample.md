# Simulated lifetime sample (S7 class)

`ageint_sample` is the result of
[`ageint_simulate()`](https://poduval.github.io/ageint/reference/ageint_simulate.md):
a sample of lifetimes together with everything needed to reproduce it
and the **true** ageing intensity function of the distribution it was
drawn from. Create objects with
[`ageint_simulate()`](https://poduval.github.io/ageint/reference/ageint_simulate.md)
rather than calling the class directly.

## Usage

``` r
ageint_sample(
  values = integer(0),
  params = integer(0),
  ai = function() NULL,
  seed = integer(0),
  distribution = character(0)
)
```

## Arguments

- values:

  Numeric vector, the sampled lifetimes.

- params:

  Named numeric vector of the distribution parameters used.

- ai:

  Function of `t` returning the true ageing intensity \\L_X(t)\\.

- seed:

  Single number, the seed of the draw.

- distribution:

  Name of the distribution, one of `"weibull"`, `"gompertz"`,
  `"makeham"`, `"invlomax"`.

## Value

An object of class `ageint_sample`.

## Details

Properties, read with `@`:

- `values`: the numeric sample.

- `params`: named numeric vector of the parameters used (including `n`).

- `ai`: the true ageing intensity function, a function of `t`.

- `seed`: the seed of the draw.

- `distribution`: one of `"weibull"`, `"gompertz"`, `"makeham"`,
  `"invlomax"`.

[`length()`](https://rdrr.io/r/base/length.html), `[`,
[`as.numeric()`](https://rdrr.io/r/base/numeric.html),
[`print()`](https://rdrr.io/r/base/print.html) and
[`format()`](https://rdrr.io/r/base/format.html) work on the sample as
on a plain numeric vector (subsetting returns a plain numeric vector).

## See also

[`ageint_simulate()`](https://poduval.github.io/ageint/reference/ageint_simulate.md),
[ageint_sample-methods](https://poduval.github.io/ageint/reference/ageint_sample-methods.md)

## Examples

``` r
x <- ageint_simulate(n = 10, shape = 2, seed = 1)
#> Following parameters are missing, set to default --> scale
length(x)
#> [1] 10
x[1:3]
#> [1] 1.1515675 0.9942477 0.7464084
x@seed
#> [1] 1
```
