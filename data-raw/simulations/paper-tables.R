# ==== Re-run the numerical study of Rasin, Sunoj and Poduval (2023) ====
# Austrian Journal of Statistics 52(5), 16-33, Section 4.1, Tables 1 to 5.
# Design: m = 1000 replications at n = 30, 50, 100; the nine decile positions
# P1..P9 (nq = 9); Gaussian kernel; bandwidth 1.06 * sd * n^(-1/5) (the default).
# Output: bias = mean(L_X - estimate), MSE and RE = MSE(Ln) / MSE(Lk) per cell,
# plus the share of runs in which Ln is undefined (NA). The paper's tables are
# not stored in the repository; compare with the published PDF.
# Run from the repo root. Full run takes about 10 minutes on 9 cores; lower
# `m` (for example 100) to check the script.

library(ageint)
library(parallel)

m <- 1000
sample_sizes <- c(30, 50, 100)
cores <- max(1L, min(9L, detectCores() - 1L))

# Paper symbols mapped to package arguments:
# * exponential: mean 0.5 is a Weibull with shape 1 (L_X is scale free)
# * Weibull: shape 4, scale 2 (the scale does not change L_X)
# * Gompertz: alpha = gamma = 2   -> shape = alpha, rate = gamma
# * Makeham: h(t) = lambda + beta * exp(alpha * t), alpha = 2, beta = 3,
#   lambda = 4 -> in VGAM::rmakeham `shape` is the multiplier beta and `scale`
#   the exponent alpha
# * inverse Lomax: F(x) = (1 + beta / x)^(-alpha), alpha = 2, beta = 3
settings <- list(
  exponential = list(distribution = "weibull", shape = 1, scale = 0.5),
  weibull = list(distribution = "weibull", shape = 4, scale = 2),
  gompertz = list(distribution = "gompertz", shape = 2, rate = 2),
  makeham = list(distribution = "makeham", shape = 3, scale = 2, epsilon = 4),
  invlomax = list(distribution = "invlomax", shape = 2, scale = 3))

cell <- function(name, n) {
  args <- settings[[name]]
  runs <- mclapply(seq_len(m), function(s) {
    suppressMessages(do.call(ageint_fit, c(list(n = n, seed = s), args)))
  }, mc.cores = cores)
  perf <- ageint_study(runs)@performance
  perf$distribution <- name
  perf$n <- n
  # share of runs in which the empirical estimator is undefined
  na_share <- rowMeans(sapply(runs, function(r) is.na(r@ln)))
  perf$na_share <- NA_real_
  perf$na_share[perf$estimator == "Ln"] <- na_share
  perf
}

cells <- expand.grid(name = names(settings), n = sample_sizes,
                     stringsAsFactors = FALSE)
results <- do.call(rbind, Map(cell, cells$name, cells$n))
rownames(results) <- NULL

# Relative efficiency per cell (NA where Ln is undefined)
w <- reshape(results[, c("distribution", "n", "position", "estimator", "mse")],
             idvar = c("distribution", "n", "position"),
             timevar = "estimator", direction = "wide")
w$RE <- w$mse.Ln / w$mse.Lk
print(w, digits = 3)

# data-raw/results/ is gitignored; do not commit saved results
dir.create("data-raw/results", showWarnings = FALSE, recursive = TRUE)
saveRDS(results, "data-raw/results/paper-tables.rds")
