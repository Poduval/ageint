# Regenerates the figures in man/figures/ used by README.md and the vignette.
# Run from the repo root: Rscript data-raw/readme-figures.R
devtools::load_all(quiet = TRUE)
dir.create("man/figures", showWarnings = FALSE, recursive = TRUE)
blue <- "#1f77b4"; red <- "#d62728"; grey <- "grey30"
png_ <- function(f, w = 1000, h = 640) png(file.path("man/figures", f), w, h, res = 150)

# 1. Estimators versus truth ------------------------------------------------
png_("estimators.png")
par(mar = c(4.2, 4.4, 2.4, 1))
r <- suppressMessages(ageint_fit(n = 100, shape = 2, scale = 2, seed = 11, nq = 19))
plot(r, ylim = c(0, 5), main = "Weibull(shape = 2, scale = 2), n = 100")
dev.off()

# 2. True L_X(t) of the supported distributions -------------------------------
png_("distributions.png")
par(mar = c(4.2, 4.4, 2.4, 1))
t <- seq(0.05, 3, length.out = 300)
mk <- function(...) suppressMessages(ageint_simulate(n = 2, ..., seed = 1))@ai
curves <- list(
  "Weibull (shape = 2)" = mk(shape = 2),
  "Gompertz (shape = 1)" = mk(shape = 1, rate = 1, distribution = "gompertz"),
  "Makeham" = mk(shape = 1, scale = 1, epsilon = 0.5, distribution = "makeham"),
  "Inverse Lomax" = mk(shape = 2, scale = 1, distribution = "invlomax"))
cols <- c("#1f77b4", "#d62728", "#2ca02c", "#9467bd")
plot(NA, xlim = range(t), ylim = c(0, 4), xlab = "t",
     ylab = expression(L[X](t)), main = "True ageing intensity functions")
for (i in seq_along(curves)) lines(t, curves[[i]](t), col = cols[i], lwd = 3)
legend("topright", names(curves), col = cols, lwd = 3, bty = "n")
dev.off()

# 3. Monte Carlo: bias and MSE -------------------------------------------------
png_("montecarlo.png", 1300, 600)
set.seed(2024)
x <- suppressMessages(lapply(1:100, function(s) ageint_fit(n = 50, shape = 2, scale = 2, nq = 9, seed = s)))
plot(ageint_study(x))
dev.off()

# 4. Real data ----------------------------------------------------------------
png_("bearings.png")
par(mar = c(4.2, 4.4, 2.4, 1))
rb <- suppressMessages(ageint_fit(input = bearings, nq = NULL, bw_value = 21))
d <- as.data.frame(rb); d <- d[is.finite(d$Ln) & is.finite(d$Lk), ]
d <- d[order(d$t), ]
plot(d$t, d$Lk, type = "n", ylim = c(0, 8), xlab = "millions of revolutions",
     ylab = expression(L[X](t)), main = "Ball bearings (n = 23)")
abline(h = 2, lty = 2, col = grey, lwd = 2)
lines(d$t, d$Ln, col = blue, lwd = 2, type = "o", pch = 16)
lines(d$t, d$Lk, col = red, lwd = 2, type = "o", pch = 17)
legend("topright", c(expression(L[n]), expression(L[k]), "Weibull, shape 2"),
       col = c(blue, red, grey), lty = c(1, 1, 2), pch = c(16, 17, NA), lwd = 2, bty = "n")
dev.off()

# 5. Logo ---------------------------------------------------------------------
png("man/figures/logo.png", 600, 695, res = 200, bg = "transparent")
par(mar = rep(0, 4), xaxs = "i", yaxs = "i"); plot.new()
plot.window(c(-1.05, 1.05), c(-1.2, 1.2), asp = 1)
a <- seq(pi / 6, 2 * pi + pi / 6, length.out = 7)[-7] + pi / 6 * 0
hx <- cos(a + pi / 6 - pi / 6 + 0) ; hy <- sin(a)
a <- pi / 2 + (0:5) * pi / 3
polygon(cos(a), sin(a), col = "#14365d", border = "#4aa3df", lwd = 6)
tt <- seq(0.05, 1, length.out = 100)
xs <- -0.62 + 1.24 * tt
lines(xs, -0.35 + 0.9 * (tt^0.5) * 0.9, col = "#ffd166", lwd = 7)
lines(xs, -0.35 + 0.9 * (tt^0.5) * 0.9 + 0 * tt, col = NA)
segments(-0.62, -0.38, 0.62, -0.38, col = "white", lwd = 3)
segments(-0.62, -0.38, -0.62, 0.55, col = "white", lwd = 3)
text(0, 0.62, "ageint", col = "white", cex = 2.4, font = 2)
text(0, -0.78, "L(t)", col = "#ffd166", cex = 2.2, font = 3)
dev.off()
