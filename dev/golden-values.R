# Records reference numbers from the pre-S7 (rs*) API into
# tests/testthat/_fixtures/golden.rds. It only runs on the old code (the commit before
# the S7 refactor); the saved file is the reference and should not be re-recorded.
#   Rscript --no-init-file dev/golden-values.R
# The refactored ageint_* functions must reproduce it (tests/testthat/test-golden.R).
suppressMessages(devtools::load_all(quiet = TRUE))
cfg <- list(
  weibull  = list(n = 40, shape = 2, scale = 1.5),
  gompertz = list(n = 40, shape = 1.5, rate = 0.5),
  makeham  = list(n = 40, shape = 0.5, scale = 1, epsilon = 0.2),
  invlomax = list(n = 40, shape = 2, scale = 1))
fit <- lapply(names(cfg), function(d) {
  r <- suppressMessages(do.call(rsKDE, c(cfg[[d]], list(distribution = d, seed = 11))))
  list(Ln = r$Ln, Lk = r$Lk, Ai = r$Ai, bw = attr(r, "bw"),
       points = attr(r, "points"), params = attr(r, "params"), seed = attr(r, "seed"))
})
names(fit) <- names(cfg)
runs <- lapply(1:5, function(i) suppressMessages(rsKDE(n = 40, shape = 1, scale = 2, seed = i)))
ext <- rsExtract(runs)
fx <- c(0.4, 0.9, 1.3, 2.2, 3.1, 0.7, 1.8, 2.6, 0.2, 1.1)
tt <- c(0.5, 1, 2)
out <- list(
  config = cfg, fit = fit,
  extract = list(performance = ext$performance, res = ext$res),
  fixed = list(x = fx, t = tt,
    pdf1 = rsPDF(tt, fx), pdf2 = rsPDF(tt, fx, bw_method = 2, km_method = 2),
    cdf = rsCDF(tt, fx), q = as.numeric(rsQuantiles(fx, 4)),
    q_probs = attr(rsQuantiles(fx, 4), "probs"),
    kernel = as.numeric(rsEmpericalKernal(tt, fx)), kernel_bw = attr(rsEmpericalKernal(tt, fx), "bw"),
    empirical = as.numeric(rsEmpericalDensity(tt, fx, bw_value = 0.5))),
  bearings = {
    r <- suppressMessages(rsKDE(input = bearings))
    list(Ln = r$Ln, Lk = r$Lk, bw = attr(r, "bw"), points = attr(r, "points"))
  })
saveRDS(out, "tests/testthat/_fixtures/golden.rds")
cat("saved; bearings class:", class(bearings), length(bearings), "\n")
