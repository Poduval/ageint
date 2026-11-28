# ==== Function ===
library(ageint)
if (FALSE) source("R/functions.R")

# ==== Generate values for single sample size ===
sample_size <- rep(30, 10)
suppressMessages(
  system.time(r <- lapply(
    sample_size, ageint_fit, shape = 2, scale = 2, bw_value = 1.5))
)

(result <- ageint_study(r))
summary(result)

# Quick QS steps ====
do.call(rbind, lapply(r, function(x) x[["Ln"]]))
do.call(rbind, lapply(r, function(x) x[["Lk"]]))

# re generate result from above seed
seed <- unlist(lapply(r, function(x) x@seed))
r <- mapply(ageint_fit, n = sample_size, seed = seed,
            MoreArgs = list(shape = 2, scale = 2, bw_value = 1.5), 
            SIMPLIFY = FALSE, USE.NAMES = TRUE)

(result_2 <- ageint_study(r))
summary(result_2)