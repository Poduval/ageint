# ==== Function ===
library(rs)
if (FALSE) source("R/functions.R")

# ==== Generate values for single sample size ===
sample_size <- rep(30, 10)
suppressMessages(
  system.time(r <- lapply(
    sample_size, rsKDE, shape = 2, scale = 2, bw_value = 1.5))
)

(result <- rsExtract(r))
summary(result)

# Quick QS steps ====
do.call(rbind, lapply(r, function(x) x[["Ln"]]))
do.call(rbind, lapply(r, function(x) x[["Lk"]]))

# re generate result from above seed
seed <- unlist(lapply(r, function(x) attr(x, "seed")))
r <- mapply(rsKDE, n = sample_size, seed = seed,
            MoreArgs = list(shape = 2, scale = 2, bw_value = 1.5), 
            SIMPLIFY = FALSE, USE.NAMES = TRUE)

(result_2 <- rsExtract(r))
summary(result_2)