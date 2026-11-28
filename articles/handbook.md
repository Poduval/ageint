# 📘 The ageint Handbook

> **This handbook is about *using* `ageint`, not about how it works
> inside.** Every code block is run when the page is built, so what you
> see is what you get on your own computer. 🧪

## 🗺️ 0. How to read this book

| You are… | Start here | Time |
|:---|:---|:---|
| 🏃 In a hurry, want a result today | [§3 Five-minute quick start](#quickstart), then [§5 Recipes](#recipes) | 15 min |
| 🎓 A PhD student starting a simulation chapter | [§1 Why](#why), [§4 One interface](#interface), [§6 Thesis workflow](#workflow) | 1 h |
| 🧠 New to ageing intensity | [§2 Theory in plain words](#theory) first | 20 min |
| 🔎 Looking something up | [§8 Cheat sheet](#cheatsheet) and [§9 Troubleshooting](#trouble) | 2 min |

Icons used throughout: 💡 idea · ✅ do this · ⚠️ watch out · 🎯 what to
report · 🔁 reproducible.

------------------------------------------------------------------------

## 🎯 1. Why this package exists

### 1.1 The research question

Machines, patients, batteries and bearings all **age**. The practical
question is not only *“how long will it last?”* but *“how fast is its
risk of failing changing as it gets older?”*

The **ageing intensity function** $`L_X(t)`$ answers exactly that with
**one number at each age $`t`$**, and that number can be compared
between very different things (a bearing measured in millions of
revolutions and a patient measured in years). 🌍

### 1.2 The problem every student meets

To publish a result about an ageing-intensity estimator you normally
have to write, test and debug all of this yourself:

| Chore | Without ageint | With ageint |
|:---|:---|:---|
| 🎲 random generator for each lifetime law | you write it | one function call |
| 🧮 the *true* L(t) formula for each law, derived and coded | you write it | one function call |
| 📐 an empirical estimator | you write it | one function call |
| 🌊 a kernel estimator (density, bandwidth, hazard integration) | you write it | one function call |
| 🔁 a loop over replications and sample sizes | you write it | one function call |
| 🌱 seeds, so that a referee can reproduce Table 3 | you write it | one function call |
| 📉 bias, MSE and relative efficiency tables | you write it | one function call |
| 🖼️ the same plot, again, for every distribution | you write it | one function call |
| ⏱️ speed: a 1000-replication study overnight | you write it | one function call |

In this very repository the legacy prototypes that grew out of the
thesis work (`dev/archive/`) total **over 1,200 lines of R**, and even
the later simulation script (`data-raw/simulations/Test-Rasin.R`) runs
to **about 200 lines** for four laws and three sample sizes. Most of
those lines are plumbing, not research. 🧰

### 1.3 The idea behind the package

![Every lifetime law enters through the same door and leaves in the same
shape.](../../reference/figures/handbook-one-interface.svg)

Every lifetime law enters through the same door and leaves in the same
shape.

💡 **The philosophy in one sentence:** *a research student should spend
their time on the question, not on re-implementing plumbing.* So
`ageint` gives you

1.  🚪 **one entry point** for every distribution
    (`distribution = "weibull"`, `"gompertz"`, …);
2.  📦 **one output shape**, so code you write for the Weibull works
    unchanged for the Makeham;
3.  🔁 **reproducibility by default**: the seed is stored inside every
    result;
4.  🎯 **the truth is always attached**: for simulated data the true
    $`L_X(t)`$ travels with the sample, so “how good is my estimator?”
    is a one-liner;
5.  🔌 **the same door for real data**: `input = your_vector`.

### 1.4 Where it helps

| Use | What you do with `ageint` |
|:---|:---|
| 🎓 **Thesis / paper simulations** | Reproduce bias/MSE/efficiency tables for the estimators |
| 🔩 **Reliability engineering** | Is a component wearing out (L \> 1) or “burning in” (L \< 1)? |
| 🏥 **Biostatistics / survival** | Compare ageing patterns of two cohorts on one scale |
| 🧑‍🏫 **Teaching** | Show students how hazard shapes translate into ageing, live |
| 🔬 **Method development** | Plug a new estimator into the same simulation loop and compare |

------------------------------------------------------------------------

## 🧠 2. The theory in plain words

You do **not** need the mathematics to use the package. This section
gives you the intuition and the *rule for reading a result*. (The full
derivations are in
[`vignette("theory")`](https://poduval.github.io/ageint/articles/theory.md).)

### 2.1 Three words: hazard, average hazard, ageing intensity

- ⚡ **Hazard $`h(t)`$**: the risk of failing *right now*, given you
  survived until $`t`$.
- 📊 **Average hazard $`H(t)/t`$**: the typical risk you carried over
  the whole life so far.
- 🧓 **Ageing intensity $`L_X(t)`$**: *right-now risk* divided by
  *average risk so far*.

``` math
L_X(t) \;=\; \frac{\text{hazard at } t}{\text{average hazard up to } t}
\;=\; \frac{t\,h(t)}{H(t)} .
```

### 2.2 The traffic light 🚦

| $`L_X(t)`$ | Meaning | Everyday picture |
|:---|:---|:---|
| 🔴 **above 1** | Risk now is **higher** than the average so far: the item is **ageing** | a car in its tenth year |
| 🟡 **equal to 1** | No change in risk: **no ageing** (exponential lifetime) | a “memoryless” component |
| 🟢 **below 1** | Risk now is **lower** than the average so far: **negative ageing** | a newborn passing infant mortality |

💡 **Special case worth remembering:** for a Weibull lifetime,
$`L_X(t)`$ equals the **shape parameter at every age**. Shape 2 means
“ageing with intensity 2, constantly”.

![](handbook_files/figure-html/traffic-1.png)

The left panel shows three Weibull hazards on very different scales; the
right panel shows that $`L_X`$ boils each one down to a **single,
comparable verdict**.

### 2.3 Not every law is constant

Most real populations are not Weibull. The package ships four lifetime
laws, each with its **true** $`L_X(t)`$ built in:

``` r

t <- seq(0.05, 3, length.out = 300)
true_L <- function(...) suppressMessages(ageint_simulate(n = 2, ..., seed = 1))@ai
curves <- list(
  "Weibull (shape 2)"     = true_L(shape = 2),
  "Gompertz (shape 1)"    = true_L(shape = 1, rate = 1, distribution = "gompertz"),
  "Makeham (ε = 0.5)"     = true_L(shape = 1, scale = 1, epsilon = 0.5, distribution = "makeham"),
  "Inverse Lomax (shape 2)" = true_L(shape = 2, scale = 1, distribution = "invlomax"))
cols4 <- c(blue, red, green, purple)
nice()
plot(NA, xlim = range(t), ylim = c(0, 4), xlab = "age t", ylab = expression(L[X](t)),
     main = "True ageing intensity of the four built-in laws")
abline(h = 1, lty = 3, col = "grey50")
for (i in seq_along(curves)) lines(t, curves[[i]](t), col = cols4[i], lwd = 3)
legend("topright", names(curves), col = cols4, lwd = 3, bty = "n")
```

![](handbook_files/figure-html/laws-1.png)

Read it like this: the Weibull is flat; the Gompertz and Makeham **start
near 1 and climb** (they age faster and faster); the inverse Lomax
**rises and then falls**, ageing and then “un-ageing”. 🎢

### 2.4 The two estimators: a plain-language comparison

In practice you only have data, not the formula. `ageint` estimates
$`L_X(t)`$ in two ways:

|  | 🟦 **Empirical, $`L_n`$** | 🟥 **Kernel, $`L_k`$** |
|:---|:---|:---|
| **Idea** | Count failures inside windows of a fixed width | Smooth the data first, then compute risk |
| **Plain picture** | A histogram | A smooth curve through the histogram |
| **Strength** | Very simple; no smoothing assumptions | Steadier, less jumpy; usually closer to the truth |
| **Weakness** | Jumpy, especially for small samples | Unstable at the very first and very last points |
| **Function** | [`ageint_empirical()`](https://poduval.github.io/ageint/reference/ageint_empirical.md) | [`ageint_kernel()`](https://poduval.github.io/ageint/reference/ageint_kernel.md) |

You rarely call them separately:
[`ageint_fit()`](https://poduval.github.io/ageint/reference/ageint_fit.md)
computes **both** at the same ages so you can compare them side by side.
✅

💡 **The one setting you will tune** is the *bandwidth* (the width of
the window, or the amount of smoothing). Think of it as the zoom level
of a magnifying glass: too small and you see noise, too large and you
blur real change. The package has sensible automatic rules;
[§5.5](#bandwidth) shows how to test their effect.

------------------------------------------------------------------------

## 🚀 3. Five-minute quick start

### 3.1 Install

``` r

install.packages("ageint")                      # once released on CRAN
# development version:
# install.packages("remotes"); remotes::install_github("Poduval/ageint")
library(ageint)
```

### 3.2 Your first result

We simulate 100 lifetimes from a Weibull law with shape 2 (so the **true
answer is L = 2**), and ask `ageint` to estimate it:

``` r

fit <- ageint_fit(n = 100, shape = 2, scale = 2, seed = 11)
fit
#> <ageint_fit> ageing intensity estimates (bandwidth = 0.3778)
#>   distribution: weibull, seed: 11
#>       t    Ln    Lk Ai
#>  0.9107 7.997 2.251  2
#>  1.3130 2.697 2.298  2
#>  1.5910 3.637 2.376  2
#>  1.7120 3.913 2.593  2
#>  1.9000 2.032 2.685  2
#>  2.1310 2.278 2.687  2
#>  2.4430 3.341 2.519  2
#>  2.5790 3.526 3.083  2
#>  3.1470 1.715 2.017  2
```

Reading the table 📋: each row is an **age `t`**. `Ln` and `Lk` are the
two estimates; `Ai` is the **truth**. And now the picture:

``` r

nice()
plot(fit, ylim = c(0, 5))
```

![](handbook_files/figure-html/first-plot-1.png)

🟦 blue = empirical, 🟥 red = kernel, dashed = truth. The red curve hugs
the truth much better than the jumpy blue one. ✅

That is the whole workflow. Everything else in this book is a variation
on these two lines.

------------------------------------------------------------------------

## 🧩 4. One interface for every distribution

This is the central design idea, so it deserves its own section.

### 4.1 The problem it removes

Normally each distribution means different code: another generator,
another formula for the true function, another plotting script. Change
the distribution in your thesis, and half your code changes.

### 4.2 The contract 🤝

`ageint` makes a **promise**: whatever the distribution, you get back
the **same two kinds of object with the same fields**.

| Step | Call | You get | Fields (read with `@`) |
|:---|:---|:---|:---|
| 🎲 simulate | `ageint_simulate(..., distribution = "…")` | an **`ageint_sample`** | `values` (lifetimes) · `params` · `ai` (true $`L_X`$ as a function) · `seed` · `distribution` |
| 📐 estimate | `ageint_fit(..., distribution = "…")` | an **`ageint_fit`** | `t` (ages) · `ln` · `lk` · `ai` (truth) · `bw` · `nq` · `params` · `seed` · `distribution` |

Because of the contract, **one piece of code works for all**:

``` r

laws <- list(
  Weibull        = list(distribution = "weibull",  shape = 2, scale = 2),
  Gompertz       = list(distribution = "gompertz", shape = 1.5, rate = 0.5),
  Makeham        = list(distribution = "makeham",  shape = 1, scale = 1, epsilon = 0.5),
  `Inverse Lomax` = list(distribution = "invlomax", shape = 2, scale = 1))

par(mfrow = c(2, 2), mar = c(4.2, 4.4, 2.6, 1), las = 1)
for (name in names(laws)) {
  fit <- suppressMessages(do.call(ageint_fit, c(list(n = 150, nq = 19, seed = 7), laws[[name]])))
  plot(fit, main = name, legend = (name == "Weibull"))
}
```

![](handbook_files/figure-html/contract-1.png)

Four distributions, **one loop, zero special cases**. (Look closely at
the Inverse Lomax panel: it is the hard case, discussed in [Recipe
5.3](#recipes).) To add a fifth law to *your* study you change one line
of the `laws` list. 🎉

### 4.3 The same door for real data 📋

If you have measured lifetimes, there is no random generation and no
true function, but the **output has the same shape**, so every tool
below still works:

``` r

rb <- suppressMessages(ageint_fit(input = bearings, nq = NULL, bw_value = 21))
class(rb)[1]
#> [1] "ageint::ageint_fit"
head(as.data.frame(rb), 3)   # same columns as a simulated fit; Ai is NA (no truth)
#>       t       Ln       Lk Ai
#> 1 17.88       NA 1.613426 NA
#> 2 28.92 4.224629 1.847273 NA
#> 3 33.00 4.820635 1.946478 NA
```

### 4.4 What every result can do

| You type | You get |
|:---|:---|
| `fit` or `print(fit)` | the table of $`t`$, $`L_n`$, $`L_k`$, truth |
| `plot(fit)` | the standard comparison plot |
| `as.data.frame(fit)` | a plain data frame, ready for `ggplot2`, `dplyr`, LaTeX |
| `fit@lk`, `fit@ln`, `fit@ai`, `fit@t`, `fit@bw`, `fit@seed` | any individual field |
| `ageint_study(list_of_fits)` | bias / MSE / efficiency across many fits |

------------------------------------------------------------------------

## 🍳 5. Recipes: the theory applied

Each recipe is **a question → the code → how to read the answer**.

### 🍳 5.1 “What does the true ageing look like for my model?”

``` r

x <- ageint_simulate(n = 50, shape = 1.5, rate = 0.5, distribution = "gompertz", seed = 1)
x
#> <ageint_sample> 50 lifetimes from the gompertz distribution
#>   parameters: n = 50, shape = 1.5, rate = 0.5
#>   seed: 1
#>  [1] 0.43690 0.58260 0.84500 1.40000 0.34420 1.37500 1.51400 0.96360 0.92010
#> [10] 0.11670 0.35060 0.30610 1.00000 0.59850 1.12500 0.74680 1.04500 1.82500
#> [19] 0.59310 1.13700 1.47800 0.35970 0.95100 0.22550 0.43930 0.60110 0.02643
#> [28] 0.59620 1.30800 0.54010 0.72660 0.88040 0.74140 0.32090 1.22400 0.97430
#> [37] 1.16500 0.19640 1.05400 0.63430 1.21200 0.94460 1.14600 0.81890 0.78850
#> [46] 1.15700 0.04562 0.72030 1.06700 1.00900
x@ai(c(0.5, 1, 2, 4))      # the true L(t) at chosen ages
#> [1] 1.421441 1.930825 3.157187 6.014909
```

🎯 *Use it for:* choosing parameters that give an interesting ageing
shape **before** you run a study. No estimation needed.

### 🍳 5.2 “How well does my estimator recover the truth in one sample?”

``` r

fit <- ageint_fit(n = 80, shape = 3, scale = 2, nq = 19, seed = 21)
nice(); plot(fit, ylim = c(0, 8), main = "Weibull shape 3, n = 80")
```

![](handbook_files/figure-html/r2-1.png)

Quantify the miss at each age, with no extra tools:

``` r

df <- as.data.frame(fit)
df$err_Ln <- df$Ln - df$Ai
df$err_Lk <- df$Lk - df$Ai
round(colMeans(abs(df[, c("err_Ln", "err_Lk")]), na.rm = TRUE), 2)   # mean absolute error
#> err_Ln err_Lk 
#>   6.27   0.51
```

✅ *How to read it:* the smaller number is the estimator that was closer
to the truth in this particular sample. (One sample is an anecdote;
[Recipe 5.6](#mc) makes it a result.)

### 🍳 5.3 “Does the answer depend on the distribution?”

Use the loop from [§4.2](#interface). To compare **a single number per
law**, collect the mean absolute error of each estimator **and how many
points it could actually be computed at**:

``` r

mae <- sapply(laws, function(p) {
  f <- suppressMessages(do.call(ageint_fit, c(list(n = 150, nq = 19, seed = 7), p)))
  d <- as.data.frame(f)
  c(Ln = mean(abs(d$Ln - d$Ai), na.rm = TRUE), Lk = mean(abs(d$Lk - d$Ai), na.rm = TRUE),
    `Ln points (of 19)` = sum(!is.na(d$Ln)))
})
round(t(mae), 2)
#>                 Ln   Lk Ln points (of 19)
#> Weibull       0.77 0.15                19
#> Gompertz      0.62 0.26                18
#> Makeham       0.40 0.29                16
#> Inverse Lomax 0.01 0.61                 1
```

⚠️ **Read the last column before the first two.** For the heavy-tailed
inverse Lomax law the automatic window of $`L_n`$ is too narrow for most
evaluation points, so $`L_n`$ exists at only a handful of them and its
“small error” is computed on almost nothing. (You can see the gaps in
the fourth panel of [§4.2](#interface).) Averaging over `NA`s is a
classic way to fool yourself; always count them. The same panel shows
that $`L_k`$ also misses the truth for this heavy-tailed law at
$`n = 150`$ (it rises where the true curve falls): the automatic
bandwidth rules are not a guarantee for every law. Try other windows
(`bw_value`, `bw_method = 2`), and treat heavy-tailed results with
caution.

### 🍳 5.4 “I have real data. What is its ageing pattern?”

Our example: the endurance (millions of revolutions) of 23 deep-groove
ball bearings, a classic reliability data set that ships with the
package as `bearings`.

``` r

rb <- suppressMessages(ageint_fit(input = bearings, nq = NULL, bw_value = 21))
d  <- as.data.frame(rb)
d  <- d[is.finite(d$Lk) & d$Lk < 6, ]      # drop the unstable last point(s)
nice()
plot(d$t, d$Lk, type = "o", pch = 17, col = red, lwd = 2, ylim = c(0, 8),
     xlab = "millions of revolutions", ylab = expression(L(t)),
     main = "Ball bearings: estimated ageing intensity")
lines(d$t, d$Ln, type = "o", pch = 16, col = blue, lwd = 2)
abline(h = 2, lty = 2); abline(h = 1, lty = 3, col = "grey50")
legend("topright", c(expression(L[n]), expression(L[k]), "Weibull fit (≈ 2)"),
       col = c(blue, red, "black"), lty = c(1, 1, 2), lwd = 2, bty = "n")
```

![](handbook_files/figure-html/r4-1.png)

🎯 *How to read it:* away from the ends the kernel curve sits **above 1
and near 2**: the bearings are **ageing**, with an intensity close to
the Weibull fit of shape ≈ 2 that engineers have long reported for this
data set. The empirical estimate swings between roughly 1.3 and 6, which
is typical of $`L_n`$ with only 23 observations.

⚠️ **Real-data rules of thumb**

- ✅ Use `nq = NULL` to evaluate at every observation, or choose `nq`
  yourself.
- ⚠️ The **first and last** points are unreliable (you may see `NA` or
  `Inf`). Report the middle.
- ⚠️ With a small sample, choose `bw_value` thoughtfully and show a
  sensitivity check ([5.5](#bandwidth)).
- ℹ️ `Ai` is `NA` because the true function of real data is unknown.

### 🍳 5.5 “Is my conclusion sensitive to the smoothing?”

A good thesis chapter shows that the finding does not hinge on a tuning
choice. Try both bandwidth rules and both kernels with the same sample:

``` r

combos <- expand.grid(bw = 1:2, kernel = 1:2)
par(mfrow = c(2, 2), mar = c(4.2, 4.4, 2.6, 1), las = 1)
for (i in seq_len(nrow(combos))) {
  f <- ageint_fit(n = 100, shape = 2, scale = 2, nq = 19, seed = 11,
                  bw_method = combos$bw[i], km_method = combos$kernel[i])
  plot(f, ylim = c(0, 5), legend = (i == 1),
       main = sprintf("bandwidth rule %d, %s kernel", combos$bw[i],
                      c("Gaussian", "Epanechnikov")[combos$kernel[i]]))
}
```

![](handbook_files/figure-html/r5-1.png)

| Setting | Values | Meaning |
|:---|:---|:---|
| `bw_method` | `1` (default), `2` | normal-reference rule, or the more outlier-robust Silverman rule |
| `km_method` | `1` (default), `2` | Gaussian kernel, or Epanechnikov kernel |
| `bw_value` | any positive number | your own fixed window for $`L_n`$ (useful on real data) |

✅ If the four panels tell the same story, say so in your paper, in one
sentence.

### 🍳 5.6 “Is the kernel estimator really better? By how much?”

One sample is an anecdote. A **Monte Carlo study** repeats the
experiment many times and averages the errors. In `ageint` this is a
single call:

``` r

study <- ageint_replicate(n = 60, reps = 200, shape = 2, scale = 2,
                          seed = 2024, study = TRUE)
summary(study)
#>   position              empirical                 kernel       RE
#> 1       P1 -3.552e+00 (3.130e+01)  2.860e-01 (1.299e-01) 2.41e+02
#> 2       P2 -2.679e+00 (2.362e+01)  1.426e-01 (6.672e-02) 3.54e+02
#> 3       P3 -9.976e-01 (2.835e+00)  6.087e-02 (5.484e-02) 5.17e+01
#> 4       P4 -7.246e-01 (1.551e+00)  9.562e-03 (6.063e-02) 2.56e+01
#> 5       P5 -4.142e-01 (8.352e-01) -3.251e-02 (7.064e-02) 1.18e+01
#> 6       P6 -2.212e-01 (5.618e-01) -6.883e-02 (8.817e-02) 6.37e+00
#> 7       P7 -6.946e-02 (3.852e-01) -1.174e-01 (1.149e-01) 3.35e+00
#> 8       P8 -5.247e-02 (4.548e-01) -2.224e-01 (2.012e-01) 2.26e+00
#> 9       P9 -7.398e-02 (5.033e-01) -5.566e-01 (6.792e-01) 7.41e-01
```

What the columns mean 📖:

| Column | Meaning | Good is… |
|:---|:---|:---|
| `position` | which evaluation point (P1 = earliest age … P9 = latest) |  |
| `empirical`, `kernel` | **bias (MSE)** of each estimator at that point | both near 0 |
| `RE` | **relative efficiency** = MSE($`L_n`$) / MSE($`L_k`$) | **above 1** means the kernel wins 🏆 |

``` r

nice(); plot(study)
```

![](handbook_files/figure-html/r6-plot-1.png)

🎯 *What to report:* the `RE` column, the sample sizes, the number of
replications and the master seed. All four are one line each in your
methods section.

💡 *Honest reading:* in this run the kernel estimator wins by a large
factor over the **middle** of the age range (RE far above 1), while **at
the latest ages** the advantage shrinks and can reverse. Tail behaviour
is a genuine feature of these estimators, and it is worth a sentence in
your discussion. ⚖️

### 🍳 5.7 “How does the sample size change things?”

Give
[`ageint_replicate()`](https://poduval.github.io/ageint/reference/ageint_replicate.md)
a **vector** of sample sizes and it returns one study per size:

``` r

studies <- ageint_replicate(n = c(30, 60, 120), reps = 150, shape = 2, scale = 2,
                            seed = 1, study = TRUE)
names(studies)
#> [1] "n=30"  "n=60"  "n=120"
```

A compact table of the efficiency by sample size (a ready-made “Table 2”
for a paper) 🧾:

``` r

re <- sapply(studies, function(s) {
  p <- s@performance
  p$mse[p$estimator == "Ln"] / p$mse[p$estimator == "Lk"]
})
rownames(re) <- paste0("P", 1:nrow(re))
knitr::kable(signif(re, 3), caption = "Relative efficiency RE = MSE(Ln) / MSE(Lk) by sample size")
```

|     |    n=30 |   n=60 |  n=120 |
|:----|--------:|-------:|-------:|
| P1  | 138.000 | 260.00 | 266.00 |
| P2  | 215.000 | 203.00 |  72.80 |
| P3  | 142.000 |  69.20 |  60.00 |
| P4  |  36.000 |  25.40 |  27.90 |
| P5  |  14.900 |  10.90 |  10.60 |
| P6  |   9.200 |   5.91 |   6.02 |
| P7  |   4.960 |   4.36 |   3.26 |
| P8  |   1.610 |   1.57 |   2.03 |
| P9  |   0.444 |   0.86 |   1.05 |

Relative efficiency RE = MSE(Ln) / MSE(Lk) by sample size {.table}

And the shrinking error as $`n`$ grows, for the kernel estimator:

``` r

mse_k <- sapply(studies, function(s) {
  p <- s@performance
  p$mse[p$estimator == "Lk"]
})
nice()
matplot(1:nrow(mse_k), mse_k, type = "o", pch = 16, lty = 1, lwd = 2,
        col = c("#9ecae1", "#4292c6", "#08519c"), xaxt = "n",
        xlab = "evaluation point", ylab = "MSE of Lk",
        main = "More data, smaller error 📉")
axis(1, at = 1:9, labels = paste0("P", 1:9))
legend("topleft", names(studies), col = c("#9ecae1", "#4292c6", "#08519c"),
       lty = 1, lwd = 2, pch = 16, bty = "n")
```

![](handbook_files/figure-html/r7c-1.png)

### 🍳 5.8 “My study takes too long.” ⏱️

The runs are independent, so spread them over your cores. **The results
are identical** whatever the number of cores:

``` r

res <- ageint_replicate(n = c(30, 50, 100), reps = 1000, shape = 2, scale = 2,
                        seed = 2024, cores = 4, study = TRUE)
```

🔁 This is also your **reproducibility guarantee**: the master `seed`
derives one seed per run, so a colleague with 2 cores gets the same
table as you with 8.

### 🍳 5.9 “I want to drop the numbers into my own plots and LaTeX” 🖼️

Everything converts to plain data frames:

``` r

df <- as.data.frame(ageint_fit(n = 60, shape = 2, scale = 2, nq = 9, seed = 3))
head(df, 3)
#>           t        Ln       Lk Ai
#> 1 0.7498953 11.812178 1.920295  2
#> 2 0.9781624  2.711131 1.990755  2
#> 3 1.4284100  3.042438 1.905371  2
```

``` r

library(ggplot2)
long <- tidyr::pivot_longer(df, c(Ln, Lk, Ai), names_to = "series", values_to = "L")
ggplot(long, aes(t, L, colour = series, linetype = series)) +
  geom_line(linewidth = 1.1) + geom_point(size = 2) +
  scale_colour_manual(values = c(Ln = blue, Lk = red, Ai = "black")) +
  scale_linetype_manual(values = c(Ln = 1, Lk = 1, Ai = 2)) +
  labs(x = "age t", y = expression(L[X](t)), title = "Publication-style figure with ggplot2") +
  theme_minimal(base_size = 13)
```

![](handbook_files/figure-html/r9-gg-1.png)

For LaTeX, the summary table converts directly:

``` r

xtable::xtable(summary(study))        # paste the output into your .tex file
knitr::kable(summary(study), format = "latex")
```

### 🍳 5.10 “Can I reproduce a result I got last year?” 🔁

Every result carries its seed:

``` r

a <- ageint_fit(n = 40, shape = 2, seed = 3)
#> Following parameters are missing, set to default --> scale
b <- ageint_fit(n = 40, shape = 2, seed = a@seed)   # a@seed is stored in the result
#> Following parameters are missing, set to default --> scale
identical(a@lk, b@lk)
#> [1] TRUE
```

Your own [`set.seed()`](https://rdrr.io/r/base/Random.html) stream is
**never disturbed** by `ageint`, so adding a simulation to an existing
script will not change your earlier random numbers. 🙌

------------------------------------------------------------------------

## 🎓 6. A thesis chapter, start to finish

![](../../reference/figures/handbook-thesis-pipeline.svg)

Here is the **complete** simulation section of a typical chapter: three
laws, three sample sizes, a bias/MSE/efficiency table for each. This is
the whole script (small `reps` here so that this page builds quickly;
use 1000 for the real thing):

``` r

library(ageint)

settings <- list(
  weibull  = list(distribution = "weibull",  shape = 4, scale = 2),
  gompertz = list(distribution = "gompertz", shape = 2, rate = 2),
  makeham  = list(distribution = "makeham",  shape = 2, scale = 3, epsilon = 4))

results <- lapply(settings, function(s)
  do.call(ageint_replicate,
          c(list(n = c(30, 50, 100), reps = 60, seed = 2024, study = TRUE), s)))

# Table for one cell of the design: Makeham, n = 50
knitr::kable(summary(results$makeham[["n=50"]]), digits = 3,
             caption = "Makeham law, n = 50: bias (MSE) and relative efficiency")
```

| position | empirical              | kernel                 | RE       |
|:---------|:-----------------------|:-----------------------|:---------|
| P1       | NaN (NaN)              | -1.421e-01 (2.263e-02) | NaN      |
| P2       | -3.427e-01 (1.177e-01) | -2.420e-01 (6.195e-02) | 1.90e+00 |
| P3       | -1.926e-01 (1.600e-01) | -3.088e-01 (9.974e-02) | 1.60e+00 |
| P4       | -2.291e-01 (2.651e-01) | -3.425e-01 (1.248e-01) | 2.12e+00 |
| P5       | -1.980e-01 (2.238e-01) | -3.181e-01 (1.138e-01) | 1.97e+00 |
| P6       | -1.980e-01 (2.018e-01) | -3.084e-01 (1.166e-01) | 1.73e+00 |
| P7       | -1.947e-01 (1.860e-01) | -3.001e-01 (1.386e-01) | 1.34e+00 |
| P8       | -1.433e-01 (2.426e-01) | -3.393e-01 (2.114e-01) | 1.15e+00 |
| P9       | -7.687e-02 (2.559e-01) | -4.966e-01 (5.134e-01) | 4.99e-01 |

Makeham law, n = 50: bias (MSE) and relative efficiency {.table}

That is roughly **12 lines** to run and tabulate a 3 × 3 design, a job
that previously needed a 200-line script. And because the data
frame/plot tools are shared, the figures are one more line:

``` r

nice(); plot(results$gompertz[["n=100"]])
```

![](handbook_files/figure-html/thesis-fig-1.png)

#### ✅ Checklist: what to write in your methods section 🎯

- the **laws and parameters** (`settings`);
- the **sample sizes** and **number of replications** (`n`, `reps`);
- the **master seed** (`seed = 2024`) and the **package version**
  (`packageVersion("ageint")`);
- the **bandwidth rule and kernel** (`bw_method`, `km_method`, or
  `bw_value`);
- the **evaluation points**: by default, the 9 equidistant sample
  quantiles (`nq = 9`);
- the **metrics**: bias, MSE and $`RE = MSE(L_n)/MSE(L_k)`$.

#### 🪜 Where the code reduction comes from

| Before | With `ageint` |
|:---|:---|
| One generator and one true-function formula per law | `distribution = "…"` |
| Nested loops over laws × sizes × replications | `ageint_replicate(n = c(…), reps = …)` |
| Hand-made bias and MSE per point | [`ageint_study()`](https://poduval.github.io/ageint/reference/ageint_study.md) / `study = TRUE` |
| Plot script per law | `plot(fit)`, `plot(study)` |
| [`set.seed()`](https://rdrr.io/r/base/Random.html) placed by hand (and forgotten) | a master `seed`, stored in the result |
| Waiting overnight | `cores = 4` |
| Copying numbers into LaTeX by hand | [`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html), `xtable()`, `kable()` |

------------------------------------------------------------------------

## 🧭 7. Choosing your path, and reading results sensibly

![](../../reference/figures/handbook-which-path.svg)

### 7.1 A reading guide for $`L_k`$ and $`L_n`$

| What you see | Likely meaning | What to do |
|:---|:---|:---|
| $`L_k`$ stays **well above 1** across the middle ages | genuine ageing 🔴 | report the level and the age range |
| $`L_k`$**hovers around 1** | little ageing, close to exponential 🟡 | consider whether a simpler model suffices |
| $`L_k`$**drops below 1** | negative ageing / early failures 🟢 | check for burn-in or mixed populations |
| $`L_n`$ jumps wildly, $`L_k`$ is calm | normal for small $`n`$ | rely on $`L_k`$, show $`L_n`$ for transparency |
| `NA` / `Inf` at the **ends** | estimator undefined there | trim the ends and say so |
| curves move a lot with `bw_method` | the data cannot pin it down | report as uncertain, add data |

### 7.2 Good practice 🌟

- 🔍 **Always plot before you tabulate.** A figure catches problems a
  table hides.
- 🌱 **Always pass a `seed`** in anything you publish.
- 🪟 **Show a sensitivity check** ([5.5](#bandwidth)); referees ask for
  it.
- 📏 **Say how many replications** you used; 100 is a sketch, 1000 is a
  result.
- 🧪 **Test on simulated data first** with a law similar to your real
  one, to learn what “good” looks like.

------------------------------------------------------------------------

## 🧾 8. Cheat sheet

| 🎯 I want to… | ✍️ Type |
|:---|:---|
| simulate lifetimes and get the true $`L_X`$ | `ageint_simulate(n = 50, shape = 2, distribution = "weibull", seed = 1)` |
| estimate and compare $`L_n`$, $`L_k`$, truth | `ageint_fit(n = 50, shape = 2, seed = 1)` |
| use **my data** | `ageint_fit(input = my_vector, nq = NULL)` |
| another law | add `distribution = "gompertz"` / `"makeham"` / `"invlomax"` |
| evaluate at more/fewer ages | `nq = 19` (or `nq = NULL` for every observation) |
| change smoothing | `bw_method = 2`, `km_method = 2`, `bw_value = 0.5` |
| plot | `plot(fit, ylim = c(0, 5))` |
| get a data frame | `as.data.frame(fit)` |
| read the true function | `fit@ai(t)` or `sample@ai(t)` |
| many runs → bias, MSE, RE | `ageint_replicate(n = c(30, 60), reps = 1000, shape = 2, study = TRUE)` |
| …on several cores | add `cores = 4` |
| summarise runs you already have | `summary(ageint_study(list_of_fits))` |
| the example data | `bearings` (23 lifetimes) |

#### Parameters of the four built-in laws

| `distribution` | Parameters | True $`L_X(t)`$ | Typical shape |
|:---|:---|:---|:---|
| `"weibull"` | `shape`, `scale` | `shape` (constant) | flat |
| `"gompertz"` | `shape`, `rate` | $`t\,a e^{at}/(e^{at}-1)`$ with $`a`$ = `shape` | rising |
| `"makeham"` | `shape`, `scale`, `epsilon` | closed form (see [`?ageint_simulate`](https://poduval.github.io/ageint/reference/ageint_simulate.md)) | rising |
| `"invlomax"` | `shape`, `scale` | closed form (see [`?ageint_simulate`](https://poduval.github.io/ageint/reference/ageint_simulate.md)) | rises, then falls |

------------------------------------------------------------------------

## 🛟 9. Troubleshooting

| Symptom | Cause | Fix |
|:---|:---|:---|
| Message *“Following parameters are missing, set to default”* | you left out a parameter | harmless; pass it explicitly to silence |
| Message *“Following parameters are not usable”* | a name does not belong to that law (e.g. `rate` for Weibull) | check the parameter table in §8 |
| `Ln` is `NA` at many or all points (a *CAUTION* message may appear) | the window is too narrow or too wide for the data (typical for heavy-tailed laws such as the inverse Lomax) | try other `bw_value`s, e.g. a multiple of the default `fit@bw`, and plot the result |
| `Inf` / `NA` at the first or last evaluation point | the estimators are unstable at the extreme ages | drop the end points, state it |
| [`ageint_replicate()`](https://poduval.github.io/ageint/reference/ageint_replicate.md) refuses `seed` in `...` | seeds are derived from one master `seed` | use the `seed` argument of [`ageint_replicate()`](https://poduval.github.io/ageint/reference/ageint_replicate.md) |
| Results differ between two machines | different package versions | report `packageVersion("ageint")` |

------------------------------------------------------------------------

## ❓ 10. FAQ

**Do I need the formulas to use the package?** No. The traffic light in
[§2.2](#theory) is enough to read results; the formulas are in
[`vignette("theory")`](https://poduval.github.io/ageint/articles/theory.md)
for when you need them.

**Why two estimators?** $`L_n`$ is the classic, assumption-light
benchmark; $`L_k`$ is the improved smooth estimator from the paper.
Reporting both lets readers judge the improvement. 📚

**Can I add my own distribution?** The four laws are built in; the
maintainers’ notes describe how a new law (random generator plus true
$`L_X`$) is added. Estimation from **real data** works for any
distribution already, through `input =`.

**Is the bivariate case supported?** Not yet; it is under development
and not part of the released package.

**How do I cite it?** Run `citation("ageint")`. The methods are from
Rasin, Sunoj and Poduval (2023), *Kernel-based Estimation of Ageing
Intensity Function: Properties and Applications*, *Austrian Journal of
Statistics* 52(5), 16-33, <https://doi.org/10.17713/ajs.v52i5.1497>.

------------------------------------------------------------------------

## 🙌 11. Credits and next steps

- 🔬 **Concept and research:** R S Rasin, S M Sunoj (the
  ageing-intensity estimators and their theory).
- 🧰 **Package engineering and maintenance:** Rakesh Poduval.
- 📖 **Go deeper:**
  [`vignette("theory")`](https://poduval.github.io/ageint/articles/theory.md)
  for the mathematics,
  [`vignette("technical")`](https://poduval.github.io/ageint/articles/technical.md)
  for the algorithms,
  [`?ageint_fit`](https://poduval.github.io/ageint/reference/ageint_fit.md)
  and friends for every argument.
- 🐞 **Found a problem or have an idea?**
  <https://github.com/Poduval/ageint/issues>

&nbsp;

    #> ageint 0.1.0 · R 4.6.2
