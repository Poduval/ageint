# Endurance of deep-groove ball bearings

Number of millions of revolutions before failure for each of 23
deep-groove ball bearings in a life test. A classic reliability data set
that is well described by a Weibull law with shape close to 2, i.e. a
roughly constant ageing intensity function \\L_X(t) \approx 2\\.

## Usage

``` r
bearings
```

## Format

A numeric vector of length 23 (millions of revolutions to failure).

## Source

Lieblein, J. and Zelen, M. (1956). Statistical investigation of the
fatigue life of deep-groove ball bearings. *Journal of Research of the
National Bureau of Standards*, 57(5), 273-316.

## See also

[`ageint_fit()`](https://poduval.github.io/ageint/reference/ageint_fit.md),
which accepts it through `input`.

## Examples

``` r
summary(bearings)
#>    Min. 1st Qu.  Median    Mean 3rd Qu.    Max. 
#>   17.88   47.04   67.80   72.22   95.88  173.40 
r <- ageint_fit(input = bearings, nq = NULL, bw_value = 21)
#> Input variable is considered
#> Parameters will not be available in the output
plot(r, ylim = c(0, 8))
```
