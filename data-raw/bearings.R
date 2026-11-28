# Builds data/bearings.rda  (run from the repo root: Rscript data-raw/bearings.R)
# Endurance of 23 deep-groove ball bearings, millions of revolutions to failure.
# Lieblein, J. and Zelen, M. (1956). Statistical investigation of the
# fatigue life of deep-groove ball bearings. J. Res. Natl. Bur. Stand. 57, 273-316.
bearings <- c(17.88, 28.92, 33.00, 41.52, 42.12, 45.60, 48.48, 51.84,
              51.96, 54.12, 55.56, 67.80, 68.64, 68.64, 68.88, 84.12,
              93.12, 98.64, 105.12, 105.84, 127.92, 128.04, 173.40)
stopifnot(length(bearings) == 23L)
save(bearings, file = "data/bearings.rda", compress = "bzip2", version = 2)
