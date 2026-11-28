# ==== Package details ====
packageDescription("ageint")
news(package = "ageint")

# ==== Function ===
# library(ageint)
if  (FALSE) {
  library(flexsurv)
  library(VGAM)
  source("R/functions.R")
}

# ==== Generate values for multiple sample size ===
sample_size <- rep(c(30, 50, 100), each = 1000)

suppressMessages(
  system.time(r <- lapply(
    sample_size, rsKDE, shape = 4, scale = 2, bw_value = 1.5,
    distribution = "weibull"))
)#1740

#rwb=r 

if (F) rsKDE(n = 30, shape = 2, scale = 2, bw_value = 3, 
             distribution = "gompertz")

stopifnot(length(r) == length(sample_size))
prefix <- "n="
names(r) <- paste0(prefix, sample_size)
table(names(r))
sample_nms <- sort(unique(names(r)))

result <- lapply(sample_nms, function(x) rsExtract(r[names(r) == x]))
names(result) <- sample_nms
lapply(result, summary)

# For latex documentation ====
if (T) lapply(result, function(x) xtable:::xtable(summary(x)))

# ==== Analysis (visualizations) ====
library(dplyr)
library(ggplot2)

# Analysis of relative efficiency  ====
RE <- bind_rows(lapply(result, summary), .id = "sample")
RE$sample <- factor(
  RE$sample, 
  levels = paste0(prefix, sort(as.numeric(gsub(prefix, "", sample_nms)))))

RE %>% 
  mutate(RE = as.numeric(RE),
         sample = ) %>% 
  ggplot(aes(sample, RE, group = 1)) +
  geom_point() + geom_line() +
  geom_hline(yintercept = 1, color = 'red', lty = 2) +
  scale_y_continuous() +
  # scale_y_continuous(labels = function(x) format(x, scientific = TRUE)) +
  facet_wrap(~position, scales = "free_y") +
  xlab("Sample Size ") + ylab("Relative Efficiency (RE)")+
  theme_classic() +
  theme(
    axis.text.x = element_text(angle = 0, vjust = 0.5, face = "bold"),
    axis.text.y = element_text(angle = 0, hjust = 0.0, face = "bold"))

# Analysis of performance  ====
(perf <- lapply(result, '[[', 'performance'))
perf <- bind_rows(perf, .id = "sample")
perf %>% count(sample, estimator)
perf %>% head()
perf$sample <-  factor(
  perf$sample, 
  levels = paste0(prefix, sort(as.numeric(gsub(prefix, "", sample_nms)))))

variable_names <- list(
  "L*(t)" = "Ln" ,
  "Ln(t)" = "Lk"
)


variable_labeller <- function(variable,value){
  return(variable_names[value])
}



perf %>% 
  ggplot(aes(sample, mse, group = position, color = position)) +
  geom_point() + geom_line() +
  facet_wrap(~estimator,labeller= variable_labeller)+
  xlab("Sample Size ") + ylab("Mean Squared Error")+
  theme_classic()+ylim(0,13)

# Analysis of residuals  ====
(resid <- lapply(result, '[[', 'res'))
resid <- bind_rows(resid, .id = "sample") %>% as_tibble()
resid %>% count(sample)
resid %>% head()

resid %>% 
  select(-sample, -bw) %>% 
  tidyr::gather(position, value, -estimator) %>% 
  ggplot() +
  geom_histogram(aes(value, fill = estimator), alpha = 2) +
  facet_wrap(~position, scale = "free") +
  theme_classic()

# Analysis of band width  ====
resid %>% 
  ggplot(aes(sample, bw)) +
  geom_boxplot() + geom_point() +
  geom_hline(yintercept = 0.02, color = 'red', lty = 2) +
  # geom_text(aes(x = 2, y = 0.02) , "asdasd", color = 'red') +
  xlab("sample size") + ylab("band width") +
  theme_classic()

# Analysis of positions ====
# Which estimator is not accounted
resid %>% 
  filter(estimator == "Lk") %>% 
  tidyr:::gather(position, value, -estimator, -sample, -bw) %>% 
  mutate(
    samplesize = as.numeric(gsub(prefix, "", sample)),
    bwAdj = sqrt(bw * samplesize) * value) %>% 
  ggplot(aes(sample = bwAdj, color = sample)) +
  stat_qq() + stat_qq_line() +
  facet_wrap(~position, scales = "free") +
  xlab("sample quantiles") + ylab("Theoretical Quantiles") + 
  theme_classic() +
  theme(legend.position = "bottom")
