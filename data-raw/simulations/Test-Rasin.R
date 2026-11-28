# ==== Package details ====
packageDescription("ageint")
news(package = "ageint")

# ==== Function ===
library(ageint)
if (FALSE) {
  library(flexsurv)
  library(VGAM)
  source("R/functions.R")
}

# ==== Generate values for multiple sample size ===
sample_size <- rep(c(30, 50, 100), each = 1000)

suppressMessages(
  system.time(r1 <- lapply(
    sample_size, ageint_fit, shape = 4, scale = 2, bw_value = 0.2,
    distribution = "weibull"))
)
suppressMessages(
  system.time(r2 <- lapply(
    sample_size, ageint_fit, shape = 2, scale = 2, bw_value = 0.075,
    distribution = "gompertz"))
)
suppressMessages(
  system.time(r3 <- lapply(
    sample_size, ageint_fit, shape = 2, scale = 3, epsilon= 4, bw_value = 0.075,
    distribution = "makeham"))
)
suppressMessages(
  system.time(r4 <- lapply(
    sample_size, ageint_fit, shape = 2, scale = 3, bw_value = 0.075,
    distribution = "invlomax"))
)

# 3 PM 5 pm 

# r=r1   #weibull
# r=r2   #gompertz
# r=r3   #makeham
# r=r4   #invlomax

if (F) ageint_fit(n = 30, shape = 2, scale = 2, bw_value = 3, 
             distribution = "gompertz")

stopifnot(length(r) == length(sample_size))
prefix <- "n="
names(r) <- paste0(prefix, sample_size)
table(names(r))
sample_nms <- sort(unique(names(r)))
(sample_lvl <- paste0(prefix, sort(as.numeric(gsub(prefix, "", sample_nms)))))

result <- lapply(sample_nms, function(x) ageint_study(r[names(r) == x]))
names(result) <- sample_nms
lapply(result, summary)

# For latex documentation ====
if (T) lapply(result, function(x) xtable:::xtable(summary(x)))

# ==== Analysis (visualizations) ====
library(dplyr)
library(ggplot2)

# Analysis of relative efficiency  ==== p 8 6
RE <- bind_rows(lapply(result, summary), .id = "sample")
RE$sample <- factor(RE$sample, levels = sample_lvl)

RE %>% 
  mutate(RE = as.numeric(RE),
         sample = ) %>% 
  ggplot(aes(sample, RE, group = 1)) +
  geom_point() + geom_line() +
  geom_hline(yintercept = 1, color = 'red', lty = 2) +
  scale_y_continuous() +
  # scale_y_continuous(labels = function(x) format(x, scientific = TRUE)) +
  facet_wrap(~position, scales = "free_y") +
  xlab("Sample Size") + ylab("Relative Efficiency (RE)")+
  theme_classic() +
  theme(
    axis.text.x = element_text(angle = 0, vjust = 0.5, face = "bold"),
    axis.text.y = element_text(angle = 0, hjust = 0.0, face = "bold"))

# Analysis of performance  ==== p 8 3 
(perf <- lapply(result, '[[', 'performance'))
perf <- bind_rows(perf, .id = "sample")
perf$sample <- factor(perf$sample, sample_lvl)
perf %>% count(sample, estimator)
perf %>% head()
perf$estimator <- ifelse(perf$estimator == "Ln", "Ln(t)", "L*(t)" )

perf %>% 
  ggplot(aes(sample, mse, group = position, color = position)) +
  geom_point() + geom_line() +
  facet_wrap(~estimator) +
  xlab("Sample Size ") + ylab("Mean Squared Error (MSE)")+
  theme_classic()+ylim(0,70)


# Analysis of residuals  ====
(resid <- lapply(result, '[[', 'res'))
resid <- bind_rows(resid, .id = "sample") %>% as_tibble()
resid %>% count(sample)
resid %>% head()

resid %>% 
  select(-sample, -bw) %>% 
  tidyr::gather(position, value, -estimator) %>% 
  ggplot() +
  geom_histogram(aes(value, fill = estimator), alpha = 1) +
  facet_wrap(~position, scale = "free") +
  theme_classic()


resid %>% 
  select(-sample, -bw) %>% 
  tidyr::gather(position, value, -estimator) %>% 
  ggplot() +
  geom_histogram(aes(value), alpha = 1) +
  facet_wrap(vars(position, estimator), scale = "free",nrow = 5) +
  theme_classic()

resid %>% 
  select(-sample, -bw) %>% 
  tidyr::gather(position, value, -estimator) %>% 
  mutate(value=(value- mean(value, na.rm=T))/sd(value,na.rm = T)) %>% 
  mutate(x = seq(min(value, na.rm = T), max(value, na.rm = T),
                 length.out=length(value))) %>% 
  mutate(y = dnorm(x, 
                   mean(value, na.rm = T), 
                   sd(value, na.rm = T))) %>% 
  ggplot(aes(x = value, y = ..density..)) + 
  geom_histogram(bins = 15, fill = "blue", color = "white", size = 2) + 
  geom_line( aes(x = x, y = y), color = "red", size = 1)+
  theme_classic()+
  #facet_wrap(vars(position, estimator), scale = "free",nrow = 5) +
  xlab("Standerised Variable for" ~ P[1])



P11=extract.kde(r1)$res %>% mutate(samplesize = 30) %>% 
  mutate(P = sqrt(bw*samplesize)*P1) %>% 
  select(P) %>% 
  mutate(x = seq(min(P), max(P), length.out=length(P))) %>% 
  mutate(y = dnorm(x, mean(P), sd(P))) %>% 
  ggplot(aes(x = P, y = ..density..)) + 
  geom_histogram(bins = 15, fill = "blue", color = "white", size = 0.2) + 
  geom_line( aes(x = x, y = y), color = "red", size = 1)+
  theme_classic()+
  xlab("Standerised Variable for" ~ P[1])


# Analysis of band width  ====
resid$sample <- factor(resid$sample, levels = sample_lvl)
resid %>% 
  ggplot(aes(sample, bw)) +
  geom_boxplot() + geom_point() +
  geom_hline(yintercept = 0.02, color = 'red', lty = 2) +
  # geom_text(aes(x = 2, y = 0.02) , "asdasd", color = 'red') +
  xlab("sample size") + ylab("band width") +
  theme_classic()

# Analysis of positions ====
resid %>% 
  filter(estimator == "Ln") %>% 
  tidyr:::gather(position, value, -estimator, -sample, -bw) %>% 
  mutate(
    samplesize = as.numeric(gsub(prefix, "", sample)),
    bwAdj = sqrt(bw * samplesize) * value) %>% 
  ggplot(aes(sample = bwAdj, color = sample)) +
  stat_qq() + stat_qq_line() +
  facet_wrap(~position, scales = "free") +
  xlab("Sample Quantiles") + ylab("Theoretical Quantiles") + 
  theme_classic() +
  theme(legend.position = "bottom")

#0.1871  0.2131  0.2340  0.2359  0.2507  0.3473 
#0.07339 0.08735 0.09757 0.10041 0.11097 0.14755 
#0.03767 0.05266 0.05436 0.05731 0.06275 0.08264
#0.06417 0.07117 0.07954 0.08038 0.08681 0.11165 
r=r1

stopifnot(length(r) == length(sample_size))
prefix <- "n="
names(r) <- paste0(prefix, sample_size)
sample_nms <- sort(unique(names(r)))
(sample_lvl <- paste0(prefix, sort(as.numeric(gsub(prefix, "", sample_nms)))))

result <- lapply(sample_nms, function(x) ageint_study(r[names(r) == x]))
names(result) <- sample_nms
lapply(result, summary)

# Analysis of residuals  ====
resid <- lapply(result, '[[', 'res')
resid <- bind_rows(resid, .id = "sample") %>% as_tibble()
summary( resid$bw)



# Real Data ########

set.seed(10)
x=rexp(200, .2)
plot(as.numeric(ageint_fit(input = x,nq=100)@ln), type ="l")
abline(as.numeric(ageint_fit(input = x,nq=100)@ln), type ="l")

