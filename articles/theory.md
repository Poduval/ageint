# Theory: the ageing intensity function and its estimators

This article states the mathematics behind `ageint`: what the ageing
intensity function is, how to read it, its closed form for the supported
lifetime laws, and how the empirical and kernel estimators are built.
The estimators are those of Rasin, Sunoj and Poduval (2023); the
formulas below are the ones the code implements. For the exact
algorithms and their numerical behaviour see
[`vignette("technical")`](https://poduval.github.io/ageint/articles/technical.md).

## 1. Definition

Let $`X \ge 0`$ be a lifetime with density $`f`$, distribution function
$`F`$, survival function $`S = 1 - F`$, hazard rate $`h = f/S`$ and
cumulative hazard $`H(t) = \int_0^t h(u)\,du = -\log S(t)`$. The
**ageing intensity function** is

``` math
L_X(t) = \frac{t\,h(t)}{H(t)} = \frac{h(t)}{H(t)/t}
       = -\frac{t\,f(t)}{S(t)\log S(t)}, \qquad t > 0 .
```

The denominator $`H(t)/t = t^{-1}\int_0^t h(u)\,du`$ is the *average
hazard* over $`(0, t]`$. Hence $`L_X(t)`$ is the ratio of the
**instantaneous hazard** to the **average hazard so far**. It is
dimensionless: if $`X`$ is rescaled to $`cX`$, $`L_{cX}(ct) = L_X(t)`$,
so only the *shape* of ageing is measured, not the time unit.

## 2. Interpretation

Differentiating the average hazard gives

``` math
\frac{d}{dt}\,\frac{H(t)}{t} = \frac{t\,h(t) - H(t)}{t^{2}}
  = \frac{H(t)}{t^{2}}\bigl(L_X(t) - 1\bigr).
```

Since $`H(t) > 0`$, the sign of $`L_X(t) - 1`$ is the sign of the slope
of the average hazard:

| $`L_X(t)`$ | meaning |
|:---|:---|
| $`> 1`$ | the current hazard exceeds the average so far: the population is **ageing** at $`t`$ |
| $`= 1`$ | hazard equals its running average (constant hazard, e.g. the exponential law) |
| $`< 1`$ | the hazard is below its running average: the population is **improving** |

Two exact consequences follow.

- $`L_X(t) \ge 1`$ for all $`t`$ if and only if $`H(t)/t`$ is
  non-decreasing, that is, if $`X`$ is **IFRA** (increasing failure rate
  average). Likewise $`L_X(t) \le 1`$ for all $`t`$ if and only if $`X`$
  is DFRA.
- If the hazard $`h`$ is non-decreasing (IFR), then $`h(t) \ge H(t)/t`$,
  so $`L_X \ge 1`$. The converse does not hold: $`L_X \ge 1`$ is a
  weaker statement than monotone hazard.

A useful reading is that $`L_X`$ measures the *intensity* of ageing, not
only its direction: $`L_X = 3`$ at $`t`$ says the current hazard is
three times the average hazard accumulated so far.

## 3. Closed forms for the supported laws

[`ageint_simulate()`](https://poduval.github.io/ageint/reference/ageint_simulate.md)
returns the true function in `@ai` for each distribution.

**Weibull** with shape $`\beta`$ and scale $`\sigma`$:
$`h(t) = \beta t^{\beta-1}/\sigma^\beta`$ and
$`H(t) = (t/\sigma)^\beta`$, so

``` math
L_X(t) = \beta \quad\text{for every } t.
```

The ageing intensity of a Weibull law is its shape parameter, which is
why it is the natural reference for checking estimators.

**Gompertz** with $`h(t) = b\,e^{at}`$:

``` math
L_X(t) = \frac{a t\,e^{at}}{e^{at} - 1},
```

independent of the rate $`b`$. It increases from $`1`$ (the limit as
$`t \to 0`$) and grows without bound, behaving like $`at`$ for large
$`t`$.

**Makeham** with hazard $`h(t) = \epsilon + a e^{bt}`$ (the
parameterisation of
[`VGAM::rmakeham`](https://rdrr.io/pkg/VGAM/man/makehamUC.html)):

``` math
L_X(t) = \frac{b t\,(\epsilon + a e^{bt})}{b\epsilon t + a(e^{bt} - 1)} .
```

**Inverse Lomax** with $`F(x) = (1 + \sigma/x)^{-\alpha}`$:

``` math
L_X(t) = -\frac{\sigma\alpha\,(1 + \sigma/t)^{-\alpha-1}}{t\,S(t)\log S(t)},
\qquad S(t) = 1 - (1 + \sigma/t)^{-\alpha}.
```

``` r

t <- seq(0.05, 4, length.out = 200)
w <- ageint_simulate(n = 5, shape = 2, scale = 1, seed = 1)
g <- ageint_simulate(n = 5, shape = 1, rate = 1, distribution = "gompertz", seed = 1)
m <- ageint_simulate(n = 5, shape = 1, scale = 1, epsilon = 0.5,
                     distribution = "makeham", seed = 1)
il <- ageint_simulate(n = 5, shape = 2, scale = 1, distribution = "invlomax", seed = 1)
plot(t, w@ai(t), type = "l", lwd = 2, ylim = c(0, 5),
     xlab = "t", ylab = expression(L[X](t)))
lines(t, g@ai(t), lwd = 2, col = 2)
lines(t, m@ai(t), lwd = 2, col = 3)
lines(t, il@ai(t), lwd = 2, col = 4)
abline(h = 1, lty = 3)
legend("topleft", c("Weibull(2)", "Gompertz", "Makeham", "Inverse Lomax"),
       col = 1:4, lwd = 2, bty = "n")
```

![](theory_files/figure-html/closed-forms-1.png)

## 4. Estimation

Given an i.i.d. sample $`X_1, \dots, X_n`$ the task is to estimate
$`L_X(t)`$ without assuming a parametric family. Both estimators plug
estimates of $`f`$, $`S`$ and $`H`$ into the definition. Each is
evaluated on a grid of points $`t`$ (by default the sample deciles,
[`ageint_quantiles()`](https://poduval.github.io/ageint/reference/ageint_quantiles.md)).

### 4.1 Empirical estimator $`L_n`$

Cut the time axis into intervals of width $`h`$ (the bandwidth). For a
point $`t`$ let $`N_1`$ be the number of observations at or beyond the
start of the interval containing $`t`$, and $`N_2`$ the number at or
beyond the start of the interval containing $`t + h`$. Then

- $`S(t)`$ is estimated by $`N_1/n`$,
- the conditional probability of failing in the interval given survival
  to its start, divided by the width, estimates the hazard:
  $`h(t) \approx (N_1 - N_2)/(N_1 h)`$.

Substituting in $`L_X(t) = -t\,h(t)/\log S(t)`$ gives

``` math
L_n(t) = -\frac{t\,(N_1 - N_2)}{N_1\,h\,\log(N_1/n)} .
```

It is a count-based, histogram-type estimator: simple and fully
non-parametric, but piecewise constant in its ingredients, so it is
rougher than the kernel estimator. It is undefined ($`N_1 = 0`$, or
$`N_1 = n`$ so that the logarithm is zero) in the extreme tails, where
the package returns `NA`.

### 4.2 Kernel estimator $`L_k`$

The kernel estimator replaces the histogram density by a smooth kernel
density estimate and uses the empirical distribution function $`F_n`$
for the survival function:

``` math
\hat f(t) = \frac{1}{nh}\sum_{i=1}^{n} K\!\Bigl(\frac{t - X_i}{h}\Bigr), \qquad
\hat F_n(t) = \frac1n\sum_{i=1}^n \mathbf 1\{X_i \le t\},
```

``` math
\hat h(t) = \frac{\hat f(t)}{1 - \hat F_n(t)}, \qquad
\hat H(t) = \int_0^t \hat h(u)\,du, \qquad
L_k(t) = \frac{t\,\hat h(t)}{\hat H(t)} .
```

The kernel $`K`$ is Gaussian (`km_method = 1`) or Epanechnikov,
$`K(u) = \tfrac34(1-u^2)\mathbf 1\{|u|\le1\}`$ (`km_method = 2`). The
integral $`\hat H`$ is computed numerically.

### 4.3 Bandwidth

Both estimators share one bandwidth, computed once from the whole sample
(not per $`t`$), with $`s`$ the sample standard deviation:

| `bw_method` | rule                                                          |
|:------------|:--------------------------------------------------------------|
| `1`         | normal reference: $`h = 1.06\,s\,n^{-1/5}`$                   |
| `2`         | Silverman: $`h = 0.9\,\min(s,\ \mathrm{IQR}/1.34)\,n^{-1/5}`$ |

Both are of order $`n^{-1/5}`$, the usual rate for kernel density
estimation. For $`L_n`$ the same number plays the role of the interval
width, and a fixed width can be supplied with `bw_value`.

## 5. Judging an estimator: bias, MSE and relative efficiency

For a simulated study, with $`\hat L`$ either $`L_n`$ or $`L_k`$ and the
true $`L_X`$ known from the simulation,
[`ageint_study()`](https://poduval.github.io/ageint/reference/ageint_study.md)
reports at each evaluation position, averaging over runs:

``` math
\text{bias} = \operatorname{mean}\bigl(L_X - \hat L\bigr), \qquad
\text{MSE} = \operatorname{mean}\bigl((L_X - \hat L)^2\bigr),
```

and the **relative efficiency** of the kernel estimator

``` math
RE = \frac{\mathrm{MSE}(L_n)}{\mathrm{MSE}(L_k)} .
```

Note the sign convention: bias is *truth minus estimate*. $`RE > 1`$
favours the kernel estimator. Runs where an estimate is `NA` are dropped
from the averages.

## 6. Limitations to keep in mind

- The ratio $`\hat h/\hat H`$ becomes unstable where $`1 - \hat F_n`$
  approaches zero, that is, beyond the largest observations. Tail
  estimates should be read with caution; `NA` and very large values
  there are expected, not bugs.
- Near $`t = 0`$ the kernel density estimate is affected by the boundary
  of the support (no boundary correction is applied), and $`\hat H(t)`$
  is small, so $`L_k`$ is also less reliable at the smallest $`t`$.
- Bandwidth rules assume reasonably smooth densities; heavy-tailed laws
  such as the inverse Lomax need larger samples.

## References

Rasin R S, Sunoj S M and Poduval R (2023). Kernel-based Estimation of
Ageing Intensity Function: Properties and Applications. *Austrian
Journal of Statistics*, 52(5), 16-33.
[doi:10.17713/ajs.v52i5.1497](https://doi.org/10.17713/ajs.v52i5.1497)
