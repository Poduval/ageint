# ==== Function ===
library(ageint)
library(dplyr)
library(ggplot2)

# X <- rexp(100, 2)
X <- c(17.88, 28.92, 33.00, 41.52, 42.12, 45.60, 48.80, 51.84, 
       51.96, 54.12, 55.56, 67.80, 68.44, 68.64, 68.88, 84.12, 
       93.12, 98.64, 105.12, 105.84, 127.92, 128.04, 173.40)
length(X)

result <- ageint_fit(input = X, nq = NULL, bw_value = 21)
df <- data.frame(X = X, Ln = result@ln, Lk = result@lk, L = 2) %>% 
  filter_all(all_vars(!is.infinite(.))) %>% 
  filter(abs(2 - Lk) <= 2)
df

df %>% 
  tidyr:::gather(Estimator, AI, -X) %>% 
  ggplot(aes(X, AI, colour = Estimator)) +
  geom_line(lwd = 1.5) + geom_point(size = 2.5) +
   ylim(1, 8.5) +
  scale_color_manual(
    labels = c(  "Lk" ="L*(t)","Ln" = expression(L["n"](t)), "L" = L["X"](t)~"="~2), 
    values = c("Ln" = "blue", "Lk" = "red", "L" = "black")) +
  ylab(expression(L["X"](t))) + xlab("t") + 
  theme_classic() +
  theme(
    axis.text.x = element_text(angle = 0, vjust = 0.5, face = "bold"),
    axis.text.y = element_text(angle = 0, hjust = 0.0, face = "bold"))

# Thesis ##### 

df %>% 
  tidyr:::gather(Estimator, AI, -X) %>% 
  ggplot(aes(X, AI, colour = Estimator)) +
  geom_line(lwd = 1.5) + geom_point(size = 2.5) +
  ylim(1, 8.5) +
  scale_color_manual(
    labels = c( "Ln" =  "L*(t)","Lk" =expression(L["n"](t)), "L" = L["X"](t)~"="~2), 
    values = c("Ln" = "blue", "Lk" = "red", "L" = "black")) +
  ylab(expression(L["X"](t))) + xlab("t") + 
  theme_classic() +
  theme(axis.text.x = element_text(angle = 0, vjust = 0.5, face = "bold"),
        axis.text.y = element_text(angle = 0, hjust = 0.0, face = "bold"))

