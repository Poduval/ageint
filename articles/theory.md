# Theory: the ageing intensity function and its estimators

This article states the mathematics behind `ageint`: what the ageing
intensity function is, how to read it, its closed form for the supported
lifetime laws, how the empirical and kernel estimators are built, and
what is known about their asymptotic behaviour. The kernel estimator and
its asymptotic results are from Rasin, Sunoj and Poduval (2023), cited
below as RSP (2023); the ageing intensity function itself is due to
Jiang, Ji and Xiao (2003). Statements taken from the paper are marked as
such and numbered as in the paper; statements marked *(derived here)*
are elementary consequences added for this article and are not claimed
by the paper. For the exact algorithms and their numerical behaviour see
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

The ratio is taken against a *baseline* hazard, here the average hazard
(Jiang et al., 2003). The larger $`L_X`$, the stronger the tendency of
$`X`$ to age (RSP 2023, Section 1).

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

**Characterisations** (RSP 2023, eq. 2 and Section 1). Since $`H' = h`$,

``` math
L_X(t) = \frac{h(t)}{H(t)/t} \iff \frac{L_X(t)}{t} = \frac{d}{dt}\log H(t)
\iff h(t) \propto \frac{d}{dt}\exp\!\Bigl\{\int_0^t \frac{L_X(u)}{u}\,du\Bigr\}.
```

So the hazard rate determines $`L_X`$ uniquely, but $`L_X`$ determines
the hazard only up to a multiplicative constant: the ageing intensity is
scale free and cannot distinguish $`h`$ from $`c\,h`$. Moreover
$`L_X(t) = c`$ for all $`t > 0`$, with $`c`$ a constant, characterises
the Weibull family with shape $`c`$.

A useful reading is that $`L_X`$ measures the *intensity* of ageing, not
only its direction: $`L_X = 3`$ at $`t`$ says the current hazard is
three times the average hazard accumulated so far.

## 3. Closed forms for the supported laws

[`ageint_simulate()`](https://poduval.github.io/ageint/reference/ageint_simulate.md)
returns the true function in `@ai` for each distribution. The first
three closed forms below appear as Examples 4.1 to 4.4 in RSP (2023),
credited there to Jiang et al. (2003) and Szymkowiak (2018); the package
parameter names follow R’s generators (`rweibull`,
[`flexsurv::rgompertz`](https://chjackson.github.io/flexsurv/reference/Gompertz.html),
[`VGAM::rmakeham`](https://rdrr.io/pkg/VGAM/man/makehamUC.html),
`rinvlomax`) and differ from the paper’s symbols, but the functions of
$`t`$ agree. The package formulas were also checked numerically against
$`t\,H'(t)/H(t)`$ computed from the distribution functions.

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

### 4.1 Empirical (classical) estimator $`L_n`$

RSP (2023, Section 2.1) take as the *classical* estimator the one of
Nanda, Bhattacharjee and Alam (2007), also analysed by Szymkowiak
(2018). Put $`N`$ units on test at $`t=0`$ and let $`N_s(t_j)`$ be the
number still surviving at the ordered time $`t_j`$. For
$`t_j < t < t_j + \Delta t_j`$,

``` math
L_n(t) = \frac{-t\,\{N_s(t_j) - N_s(t_j + \Delta t_j)\}}
              {N_s(t_j)\,\Delta t_j\,\log\!\bigl(N_s(t_j)/N\bigr)}
\qquad\text{(RSP eq. 3).}
```

In the package the interval width $`\Delta t_j`$ is the bandwidth. In
terms of the counts: cut the time axis into intervals of width $`h`$
(the bandwidth). For a point $`t`$ let $`N_1`$ be the number of
observations at or beyond the start of the interval containing $`t`$,
and $`N_2`$ the number at or beyond the start of the interval containing
$`t + h`$. Then

- $`S(t)`$ is estimated by $`N_1/n`$,
- the conditional probability of failing in the interval given survival
  to its start, divided by the width, estimates the hazard:
  $`h(t) \approx (N_1 - N_2)/(N_1 h)`$.

Substituting in $`L_X(t) = -t\,h(t)/\log S(t)`$ gives the same
estimator, written with $`N = n`$:

``` math
L_n(t) = -\frac{t\,(N_1 - N_2)}{N_1\,h\,\log(N_1/n)} .
```

It is a count-based, histogram-type estimator: simple and fully
non-parametric, but piecewise constant in its ingredients, so it is
rougher than the kernel estimator. It is undefined ($`N_1 = 0`$, or
$`N_1 = n`$ so that the logarithm is zero) in the extreme tails, where
the package returns `NA`.

### 4.2 Kernel estimator $`L_k`$

RSP (2023, Section 2.2) propose combining kernel estimators of the
hazard and of the cumulative hazard, following the density-ratio
approach of Chen, Hsu and Liaw (2009), and denote the result $`L_n^{*}`$
(the package’s $`L_k`$). Earlier, Misra and Bhattacharjee (2018) used a
plug-in with the Nelson-Aalen hazard estimator for censored data,
without asymptotics. The kernel estimator replaces the histogram density
by a smooth kernel density estimate and uses the empirical distribution
function $`F_n`$ for the survival function:

``` math
\hat f(t) = \frac{1}{nh}\sum_{i=1}^{n} K\!\Bigl(\frac{t - X_i}{h}\Bigr), \qquad
\hat F_n(t) = \frac1n\sum_{i=1}^n \mathbf 1\{X_i \le t\},
```

``` math
\hat h(t) = \frac{\hat f(t)}{1 - \hat F_n(t)}, \qquad
\hat H(t) = \int_0^t \hat h(u)\,du, \qquad
L_k(t) = \frac{t\,\hat h(t)}{\hat H(t)} \qquad\text{(RSP eqs. 4 to 8).}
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

Note on naming: RSP (2023, Section 4.1) call $`1.06\,s\,n^{-1/5}`$
“Silverman’s rule” and use it in all their simulations; the package
labels it the normal-reference rule and reserves “Silverman” for rule 2,
and `bw_method = 1` is the default, as in the paper. Both are of order
$`n^{-1/5}`$, the usual rate for kernel density estimation. For $`L_n`$
the same number plays the role of the interval width, and a fixed width
can be supplied with `bw_value`.

## 5. Asymptotic theory

This section reproduces the results of RSP (2023, Section 3) for the
kernel estimator $`L_k = L_n^{*}`$, with the paper’s bandwidth $`b`$
(the package’s `bw`). The paper proves them for the i.i.d.
complete-sample case. It gives no asymptotic results for the empirical
estimator $`L_n`$; for that estimator the evidence in the paper is
numerical (Section 7).

**Decomposition.** A Taylor expansion of $`1/\hat H(t)`$ about $`H(t)`$
gives (RSP eqs. 9 and 10)

``` math
L_k(t) = \frac{t\,\hat h(t)}{H(t)}
 - \frac{\bigl(\hat H(t) - H(t)\bigr)\,t\,\hat h(t)}{H(t)^2} + R_n(t),
```

where $`R_n`$ is the Taylor remainder, so that (RSP eq. 13)

``` math
L_k(t) - L_X(t) = \frac{t\,(\hat h(t) - h(t))}{H(t)}
 - \frac{t\,h(t)\,(\hat H(t) - H(t))}{H(t)^2}
 - \frac{t\,(\hat H(t)-H(t))(\hat h(t)-h(t))}{H(t)^2}
 + t(\hat h(t) - h(t))R_n + t\,h(t)R_n .
```

The error of $`L_k`$ is thus driven by the errors of the hazard estimate
$`\hat h`$ and of the cumulative hazard estimate $`\hat H`$.

**Theorem 3.1 (bias and MSE).** The paper gives exact expressions

``` math
\operatorname{Bias}(L_k(t)) = \frac{t\operatorname{Bias}(\hat h(t))}{H(t)}
 - \frac{t\operatorname{Cov}(\hat H(t),\hat h(t))}{H(t)^2}
 - \frac{t\,h(t)\operatorname{Bias}(\hat H(t))}{H(t)^2}
 + t\,E\bigl((\hat h(t)-h(t))R_n\bigr) + t\,h(t)E(R_n),
```

and the corresponding expression for $`\operatorname{MSE}(L_k(t))`$ (RSP
eq. 12) in terms of $`\operatorname{MSE}(\hat h)`$,
$`\operatorname{MSE}(\hat H)`$ and moments of $`R_n`$.

**Theorem 3.2 (weak consistency).** If $`b \to 0`$ and $`n \to \infty`$
with $`nb \to \infty`$ (equivalently $`1/(nb) \to 0`$), then
$`\operatorname{Bias}(L_k(t)) \to 0`$ and
$`\operatorname{MSE}(L_k(t)) \to 0`$. Hence $`L_k`$ is asymptotically
unbiased and consistent in mean square. The paper’s argument bounds the
remainder $`R_n`$ using Rao (2014) and Chen et al. (2009), and uses that
$`\hat h`$ and $`\hat H`$ are consistent for $`h`$ and $`H`$.

**Theorem 3.3 (integrated consistency).** Under the assumptions of
Theorem 3.2, $`L_k`$ is consistent in integrated quadratic mean:

``` math
\lim_{n\to\infty} E\int \bigl(L_k(t) - L_X(t)\bigr)^2\,dt = 0 .
```

For the bandwidth, the paper recalls the standard density result: under
weak assumptions on $`f`$ and $`K`$,
$`\mathrm{MISE}(b) = \mathrm{AMISE}(b) + o\bigl(1/(nb) + b^4\bigr)`$
with

``` math
\mathrm{AMISE}(b) = \frac{R(K)}{nb} + \frac14\,m_2(K)^2\,b^4\,R(f''),
\qquad R(g) = \int g^2,\quad m_2(K) = \int t^2K(t)\,dt .
```

*(Derived here.)* Setting the derivative in $`b`$ to zero gives
$`b_{\mathrm{opt}} = \bigl\{R(K)/(m_2(K)^2R(f'')\,n)\bigr\}^{1/5} \propto n^{-1/5}`$,
which is why both package bandwidth rules are proportional to
$`n^{-1/5}`$. Note that this is the optimality criterion for the
*density* $`f`$; the paper does not derive a bandwidth that is optimal
for $`L_X`$ itself.

**Theorem 3.4 (asymptotic normality).** If $`b \to 0`$,
$`n \to \infty`$, $`nb \to \infty`$ and $`1/(nb) \to 0`$, then

``` math
\sqrt{nb}\,\bigl(L_k(t) - L_X(t)\bigr) \;\xrightarrow{d}\; N(\mu, \sigma^2).
```

The proof writes
$`\sqrt{nb}\,(t\hat h/\hat H - t h/H) = (t/\hat H)\,\sqrt{nb}(\hat h - h) - (t h/(H\hat H))\,\sqrt{nb}(\hat H - H)`$
and uses the joint asymptotic normality of $`\hat h`$ and $`\hat H`$
(Chen et al., 2009, Remark 4). The paper states the limit with a mean
$`\mu`$ and a variance $`\sigma^2`$ but does not give explicit
expressions for them, so they are not available as a formula for
confidence intervals in this package. The paper checks the normality
numerically with Q-Q plots of the standardised estimates at the nine
decile positions (its Figure 3), noting that the normal shape improves
with the sample size.

Two practical remarks, both about the paper’s own statements:

- the results are pointwise in $`t`$ for fixed $`t > 0`$, with
  $`H(t) > 0`$, and say nothing uniform over the right tail where
  $`1 - \hat F_n`$ vanishes;
- the theorems are asymptotic. Finite-sample behaviour, in particular at
  the extreme quantiles, is studied by simulation only.

## 6. Judging an estimator: bias, MSE and relative efficiency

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

## 7. What the paper’s numerical study found

**Design** (RSP 2023, Section 4.1). $`m = 1000`$ replications at each of
$`n = 30, 50, 100`$, evaluated at the nine decile positions
$`P_1, \dots, P_9`$ of the sample (the package default, `nq = 9`), with
the Gaussian kernel and bandwidth $`1.06\,s\,n^{-1/5}`$. The laws were
exponential with mean $`0.5`$ (Table 1), then Weibull (shape 4, scale
2), Gompertz ($`\gamma = \alpha = 2`$), Makeham ($`\alpha = 2`$,
$`\beta = 3`$, $`\lambda = 4`$) and inverse Lomax ($`\alpha = 2`$,
$`\beta = 3`$) (Tables 2 to 5).

**Findings, as stated by the authors.**

- Bias and MSE of $`L_k`$ decrease as $`n`$ grows.
- In most cases $`RE = \mathrm{MSE}(L_n)/\mathrm{MSE}(L_k)`$ exceeds
  one, so the kernel estimator outperforms the classical estimator, and
  the MSE of $`L_n`$ is much more scattered across positions than that
  of $`L_k`$.
- The Q-Q plots indicate normality improving with $`n`$.
- The paper does not claim $`RE > 1`$ uniformly: individual positions
  and sample sizes give $`RE < 1`$ (for example, the Weibull law at
  $`n = 30`$, position $`P_9`$, in its Table 2, where
  $`RE \approx 0.78`$).
- At $`n = 50`$ and $`100`$ the empirical estimator is undefined at
  $`P_1`$ for the exponential law, and at some positions for other laws;
  these cells are blank in the tables. This is the `NA` behaviour of
  [`ageint_empirical()`](https://poduval.github.io/ageint/reference/ageint_empirical.md).

You can repeat a small version of this design with
[`ageint_study()`](https://poduval.github.io/ageint/reference/ageint_study.md);
see
[`vignette("technical")`](https://poduval.github.io/ageint/articles/technical.md).

### Re-running the design with the package

The design was re-run with the package (1000 replications, the same
sample sizes and positions, default bandwidth rule; script
`data-raw/simulations/paper-tables.R` in the source repository). The
seeds of the paper are not known, so the comparison is of Monte Carlo
summaries.

- **Gompertz and Weibull.** The package reproduces the paper’s tables.
  The median ratio of the kernel MSE (package over paper) is 0.98 for
  Gompertz and 1.12 for Weibull, and the sign of the kernel bias agrees
  in 27 of 27 and 25 of 27 cells. The one exception is the paper’s
  Weibull kernel results at $`n = 100`$, where the paper’s bias at some
  positions (for example $`P_2`$, $`+0.92`$) is larger than at
  $`n = 30`$, while the package gives a smooth decrease.
- **Makeham.** The empirical estimator agrees (median MSE ratio 0.95),
  but the package’s kernel MSE is about four times the paper’s. Reading
  the paper’s parameters the other way round makes no difference.
- **Exponential and inverse Lomax.** The tables are not reproduced. The
  paper’s Table 1 kernel columns at $`n = 30`$ and $`n = 100`$ are
  almost identical to its Weibull Table 2 (differences of about $`0.01`$
  in bias), although the true $`L_X`$ differs (1 versus 4), which
  suggests they come from the same run. The paper’s inverse Lomax kernel
  rows have $`\mathrm{MSE} \approx \mathrm{bias}^2`$ at every position
  and sample size (about $`-2.2`$ and $`5.1`$), that is, almost no
  variance, which a smooth estimator on heavy-tailed data does not show.
  The package gives an MSE of about $`0.3`$ there.
- **Relative efficiency.** $`L_k`$ beats $`L_n`$ in most cells for
  Weibull (24 of 27), Gompertz (24 of 27) and Makeham (21 of 24), as in
  the paper. It is weaker for the exponential (16 of 24) and does not
  hold for the inverse Lomax (2 of 18 comparable cells).

Two finite-sample features of the package explain part of the
differences and are worth knowing:

- **$`L_n`$ is undefined near zero.** When $`t`$ lies in the first
  interval $`[0, h)`$, $`N_1 = n`$ and $`\log(N_1/n) = 0`$, so
  [`ageint_empirical()`](https://poduval.github.io/ageint/reference/ageint_empirical.md)
  returns `NA`. This happens at the lowest deciles, for example at
  $`P_1`$ and $`P_2`$ for the exponential law at $`n = 30`$ (almost
  always), while the paper reports finite values in some of these cells.
- **Boundary bias of $`L_k`$.** The Gaussian kernel is not corrected at
  $`t = 0`$. At low quantiles the bandwidth can exceed $`t`$: for the
  exponential law with mean $`0.5`$ at $`n = 100`$, $`h \approx 0.21`$
  while the first decile is $`\approx 0.05`$. The kernel bias at such
  positions (about $`-0.15`$ for Makeham and the exponential at $`P_1`$)
  therefore does not shrink between $`n = 30`$ and $`n = 100`$. The
  paper’s consistency results are for fixed $`t > 0`$ as $`b \to 0`$ and
  are not contradicted, but the convergence is slow at these positions.

**Real data** (RSP 2023, Section 4.2). The `bearings` data are the
millions of revolutions to failure of 23 deep-groove ball bearings
(Kundu and Manglick, 2004), who found a Weibull law with shape about 2
to fit best; the authors report a Kolmogorov-Smirnov distance of
$`0.1521`$ (p-value $`0.63`$). Both $`L_n`$ and $`L_k`$ oscillate around
the Weibull value $`L_X = 2`$, and the authors report that the proposed
kernel estimate lies closer to it than the others (its Figure 6). The
authors suggest two uses of the estimator: to examine the ageing
behaviour of a lifetime, and, because a constant $`L_X`$ characterises
the Weibull family, to help identify the underlying distribution.

## 8. Limitations to keep in mind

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

Chen S M, Hsu Y S and Liaw J T (2009). On kernel estimators of density
ratio. *Statistics*, 43(5), 463-479.

Jiang R, Ji P and Xiao X (2003). Aging property of unimodal failure rate
models. *Reliability Engineering & System Safety*, 79(1), 113-116.

Kundu D and Manglick A (2004). Discriminating between the Weibull and
log-normal distributions. *Naval Research Logistics*, 51(6), 893-905.

Misra S K and Bhattacharjee S (2018). A case study of aging intensity
function on censored data. *Alexandria Engineering Journal*, 57(4),
3931-3952.

Nanda A K, Bhattacharjee S and Alam S S (2007). Properties of aging
intensity function. *Statistics & Probability Letters*, 77(4), 365-373.

Rao B L S P (2014). *Nonparametric Functional Estimation*. Academic
Press.

Szymkowiak M (2018). Characterizations of distributions through aging
intensity. *IEEE Transactions on Reliability*, 67(2), 446-458.

Rasin R S, Sunoj S M and Poduval R (2023) \[RSP (2023)\]. Kernel-based
Estimation of Ageing Intensity Function: Properties and Applications.
*Austrian Journal of Statistics*, 52(5), 16-33.
[doi:10.17713/ajs.v52i5.1497](https://doi.org/10.17713/ajs.v52i5.1497)
