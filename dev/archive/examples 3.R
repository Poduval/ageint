# ==== Function ===
source("functions 3.R")

#' extract.kde
#' @description extracting components from a list of kde output
#' 
#' @param c component position
#' @param x kde list of results
#' 
#' @examples 
#' r <- lapply(rep(30, 10), kde, 1)
#' extract.kde(r)
#' extract.kde(r)$res
#' attr(extract.kde(r), "sample_size")
#' 
extract.kde <- function(x) {
  
  nc <- mean(unlist(lapply(x, length)))
  ns <- length(x)
  ps <- paste0("P", 1:nc)
  nn <- mean(unlist(lapply(x, attr, "sample_size")))
  
  # extract residuals and bandwidth ====
  r_ <- function(c, r) r[[c]] - 1
  b_ <- function(c, r) attr(r[[c]], "bw")
  r <- data.frame(1:ns, 
                  do.call(rbind, lapply(1:ns, b_, x)),
                  do.call(rbind, lapply(1:ns, r_, x)))
  names(r) <- c("sample", "bw", ps)
  
  # calculate bias and mse ====
  p <- cbind.data.frame(ps,
                        apply(r[-c(1, 2)], 2, function(x) mean(x)),
                        apply(r[-c(1, 2)], 2, function(x) mean(x^2)))
  
  names(p) <- c("position", "bias", "mse")
  rownames(p) <- 1:nc
  
  # returning output ====
  structure(list(performance = p, res = r), 
            sample_size = nn, class = "extract.kde")
}

#' print.extract.kde
#' @description print method for class extract.kde
#' 
print.extract.kde <- function(x) {
  print(x$performance)
}

# ==== Generate values for various samples ===
m <- 1000
# system.time(r1 <- lapply(rep(30, m), kde, 1))
# system.time(r2 <- lapply(rep(50, m), kde, 1))
# system.time(r3 <- lapply(rep(100, m), kde, 1))

extract.kde(r1) 
extract.kde(r2)
extract.kde(r3)

xtable(cbind(extract.kde(r1)[[1]][-1],
      extract.kde(r2)[[1]][-1],
      extract.kde(r3)[[1]][-1]))
      

# ==== Analysis ====
library(xtable)
library(dplyr)
library(ggplot2)
library(gridExtra)
library(purrr)
library(tibble)
library(cowplot)


# ==== Plot for Bias ====
extract.kde(r1)$performance %>% mutate(samplesize = 30) %>% 
  bind_rows(extract.kde(r2)$performance %>% mutate(samplesize = 50)) %>% 
  bind_rows(extract.kde(r3)$performance %>% mutate(samplesize = 100)) %>% 
  mutate(samplesize = as.factor(samplesize)) %>% 
  ggplot(aes(samplesize, bias, group = position, color = position)) +
  geom_point() +
  geom_line() +
  theme_classic()+
  xlab("Sample Size ") + ylab("Bias")+
  ylim(-.2,.65)
#8*3 bias
# ==== Plot for MSE ====
extract.kde(r1)$performance %>% mutate(samplesize = 30) %>% 
  bind_rows(extract.kde(r2)$performance %>% mutate(samplesize = 50)) %>% 
  bind_rows(extract.kde(r3)$performance %>% mutate(samplesize = 100)) %>% 
  mutate(samplesize = as.factor(samplesize)) %>% 
  ggplot(aes(samplesize, mse, group = position, color = position)) +
  geom_point() +
  geom_line() +
  theme_classic()+
  xlab("Sample Size ") + ylab("Mean Sum of Square")+
  ylim(-.001,.11)
#8*3 msc

# ==== Plot: BW ====

extract.kde(r1)$res %>% 
  bind_rows(extract.kde(r2)$res) %>% 
  bind_rows(extract.kde(r3)$res) %>% 
  mutate(sample=(sample)) %>% 
  mutate(samplesize = rep(c("n=030","n=050","n=100"),each=m)) %>% 
  ggplot(aes(sample, bw, group = samplesize, color = samplesize)) +
  geom_point() +
  geom_line() +
  theme_classic()+
  xlab("Replications") + ylab("Band Width")+
  labs(color = "Sample Size\n")


# ==== Plot for Quantile ====
P1=extract.kde(r1)$res %>% mutate(samplesize = 30) %>% 
    bind_rows(extract.kde(r2)$res %>% mutate(samplesize = 50)) %>% 
    bind_rows(extract.kde(r3)$res %>% mutate(samplesize = 100)) %>% 
    mutate(P = sqrt(bw*samplesize)*P1) %>% 
    mutate(temp = rep(c("n=030","n=050","n=100"),each=m)) %>% 
    select(temp,P) %>% 
    ggplot(aes( sample=P,  color = temp)) +
    stat_qq() +
    stat_qq_line()+
    theme_classic()+
    xlab("Sample Quantiles") + ylab("Theoretical Quantiles")+
    labs(color = "Sample Size\n")

P2=extract.kde(r1)$res %>% mutate(samplesize = 30) %>% 
  bind_rows(extract.kde(r2)$res %>% mutate(samplesize = 50)) %>% 
  bind_rows(extract.kde(r3)$res %>% mutate(samplesize = 100)) %>% 
  mutate(P = sqrt(bw*samplesize)*P2) %>% 
  mutate(samplesize = (samplesize)) %>% 
  select(samplesize,P) %>% 
  ggplot(aes( sample=P,  color = factor(samplesize))) +
  stat_qq() +
  stat_qq_line()+
  theme_classic()+
  xlab("Sample Quantiles") + ylab("Theoretical Quantiles")+
  theme(legend.position="none")+
  labs(color = "Sample Size\n")

P3=extract.kde(r1)$res %>% mutate(samplesize = 30) %>% 
  bind_rows(extract.kde(r2)$res %>% mutate(samplesize = 50)) %>% 
  bind_rows(extract.kde(r3)$res %>% mutate(samplesize = 100)) %>% 
  mutate(P = sqrt(bw*samplesize)*P3) %>% 
  mutate(samplesize = (samplesize)) %>% 
  select(samplesize,P) %>% 
  ggplot(aes( sample=P,  color = factor(samplesize))) +
  stat_qq() +
  stat_qq_line()+
  theme_classic()+
  xlab("Sample Quantiles") + ylab("Theoretical Quantiles")+
  theme(legend.position="none")+
  labs(color = "Sample Size\n")

P4=extract.kde(r1)$res %>% mutate(samplesize = 30) %>% 
  bind_rows(extract.kde(r2)$res %>% mutate(samplesize = 50)) %>% 
  bind_rows(extract.kde(r3)$res %>% mutate(samplesize = 100)) %>% 
  mutate(P = sqrt(bw*samplesize)*P4) %>% 
  mutate(samplesize = (samplesize)) %>% 
  select(samplesize,P) %>% 
  ggplot(aes( sample=P,  color = factor(samplesize))) +
  stat_qq() +
  stat_qq_line()+
  theme_classic()+
  xlab("Sample Quantiles") + ylab("Theoretical Quantiles")+
  theme(legend.position="none")+
  labs(color = "Sample Size\n")

P5=extract.kde(r1)$res %>% mutate(samplesize = 30) %>% 
  bind_rows(extract.kde(r2)$res %>% mutate(samplesize = 50)) %>% 
  bind_rows(extract.kde(r3)$res %>% mutate(samplesize = 100)) %>% 
  mutate(P = sqrt(bw*samplesize)*P5) %>% 
  mutate(samplesize = (samplesize)) %>% 
  select(samplesize,P) %>% 
  ggplot(aes( sample=P,  color = factor(samplesize))) +
  stat_qq() +
  stat_qq_line()+
  theme_classic()+
  xlab("Sample Quantiles") + ylab("Theoretical Quantiles")+
  theme(legend.position="none")+
  labs(color = "Sample Size\n")

P6=extract.kde(r1)$res %>% mutate(samplesize = 30) %>% 
  bind_rows(extract.kde(r2)$res %>% mutate(samplesize = 50)) %>% 
  bind_rows(extract.kde(r3)$res %>% mutate(samplesize = 100)) %>% 
  mutate(P = sqrt(bw*samplesize)*P6) %>% 
  mutate(samplesize = (samplesize)) %>% 
  select(samplesize,P) %>% 
  ggplot(aes( sample=P,  color = factor(samplesize))) +
  stat_qq() +
  stat_qq_line()+
  theme_classic()+
  xlab("Sample Quantiles") + ylab("Theoretical Quantiles")+
  theme(legend.position="none")+
  labs(color = "Sample Size\n")

P7=extract.kde(r1)$res %>% mutate(samplesize = 30) %>% 
  bind_rows(extract.kde(r2)$res %>% mutate(samplesize = 50)) %>% 
  bind_rows(extract.kde(r3)$res %>% mutate(samplesize = 100)) %>% 
  mutate(P = sqrt(bw*samplesize)*P7) %>% 
  mutate(samplesize = (samplesize)) %>% 
  select(samplesize,P) %>% 
  ggplot(aes( sample=P,  color = factor(samplesize))) +
  stat_qq() +
  stat_qq_line()+
  theme_classic()+
  xlab("Sample Quantiles") + ylab("Theoretical Quantiles")+
  theme(legend.position="none")+
  labs(color = "Sample Size\n")

P8=extract.kde(r1)$res %>% mutate(samplesize = 30) %>% 
  bind_rows(extract.kde(r2)$res %>% mutate(samplesize = 50)) %>% 
  bind_rows(extract.kde(r3)$res %>% mutate(samplesize = 100)) %>% 
  mutate(P = sqrt(bw*samplesize)*P8) %>% 
  mutate(samplesize = (samplesize)) %>% 
  select(samplesize,P) %>% 
  ggplot(aes( sample=P,  color = factor(samplesize))) +
  stat_qq() +
  stat_qq_line()+
  theme_classic()+
  xlab("Sample Quantiles") + ylab("Theoretical Quantiles")+
  theme(legend.position="none")+
  labs(color = "Sample Size\n")

P9=extract.kde(r1)$res %>% mutate(samplesize = 30) %>% 
  bind_rows(extract.kde(r2)$res %>% mutate(samplesize = 50)) %>% 
  bind_rows(extract.kde(r3)$res %>% mutate(samplesize = 100)) %>% 
  mutate(P = sqrt(bw*samplesize)*P9) %>% 
  mutate(samplesize = (samplesize)) %>% 
  select(samplesize,P) %>% 
  ggplot(aes( sample=P,  color = factor(samplesize))) +
  stat_qq() +
  stat_qq_line()+
  theme_classic()+
  xlab("Sample Quantiles") + ylab("Theoretical Quantiles")+
  labs(color = "Sample Size\n")+
  theme(legend.position="none")+
  ylim(-20,20)
  
  legend <- get_legend(P1)
  P1 = P1 + theme(legend.position="none")
  
  PP=plot_grid(P1,P2,P3,P4,P5,P6,P7,P8,P9,ncol=3,
               labels = c("P1","P2","P3","P4","P5","P6","P7","P8","P9" ),
               align="hv",
               hjust=0)
  plot_grid(PP, legend)
  grid.arrange(PP, legend, ncol = 2, nrow = 1, widths=c(2.3, 0.3))  

#10*12
  
  
  
# ==== Plot: Histogram ====
  # ==== Plot I ====
  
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
  
  P12=extract.kde(r1)$res %>% mutate(samplesize = 50) %>% 
    mutate(P = sqrt(bw*samplesize)*P1) %>% 
    select(P) %>% 
    mutate(x = seq(min(P), max(P), length.out=length(P))) %>% 
    mutate(y = dnorm(x, mean(P), sd(P))) %>% 
    ggplot(aes(x = P, y = ..density..)) + 
    geom_histogram(bins = 15, fill = "blue", color = "white", size = 0.2) + 
    geom_line( aes(x = x, y = y), color = "red", size = 1)+
    theme_classic()+
    xlab("Standerised Variable for" ~ P[1])+
    ylim(0, 2.20)
  
  P13=extract.kde(r1)$res %>% mutate(samplesize = 100) %>% 
    mutate(P = sqrt(bw*samplesize)*P1) %>% 
    select(P) %>% 
    mutate(x = seq(min(P), max(P), length.out=length(P))) %>% 
    mutate(y = dnorm(x, mean(P), sd(P))) %>% 
    ggplot(aes(x = P, y = ..density..)) + 
    geom_histogram(bins = 15, fill = "blue", color = "white", size = 0.2) + 
    geom_line( aes(x = x, y = y), color = "red", size = 1)+
    theme_classic()+
    xlab("Standerised Variable for" ~ P[1])
  
  # ==== Plot II ====
  P21=extract.kde(r1)$res %>% mutate(samplesize = 30) %>% 
    mutate(P = sqrt(bw*samplesize)*P2) %>% 
    select(P) %>% 
    mutate(x = seq(min(P), max(P), length.out=length(P))) %>% 
    mutate(y = dnorm(x, mean(P), sd(P))) %>% 
    ggplot(aes(x = P, y = ..density..)) + 
    geom_histogram(bins = 15, fill = "blue", color = "white", size = 0.2) + 
    geom_line( aes(x = x, y = y), color = "red", size = 1)+
    theme_classic()+
    xlab("Standerised Variable for" ~ P[2])
  
  P22=extract.kde(r1)$res %>% mutate(samplesize = 50) %>% 
    mutate(P = sqrt(bw*samplesize)*P2) %>% 
    select(P) %>% 
    mutate(x = seq(min(P), max(P), length.out=length(P))) %>% 
    mutate(y = dnorm(x, mean(P), sd(P))) %>% 
    ggplot(aes(x = P, y = ..density..)) + 
    geom_histogram(bins = 15, fill = "blue", color = "white", size = 0.2) + 
    geom_line( aes(x = x, y = y), color = "red", size = 1)+
    theme_classic()+
    xlab("Standerised Variable for" ~ P[2])
  
  P23=extract.kde(r1)$res %>% mutate(samplesize = 100) %>% 
    mutate(P = sqrt(bw*samplesize)*P2) %>% 
    select(P) %>% 
    mutate(x = seq(min(P), max(P), length.out=length(P))) %>% 
    mutate(y = dnorm(x, mean(P), sd(P))) %>% 
    ggplot(aes(x = P, y = ..density..)) + 
    geom_histogram(bins = 15, fill = "blue", color = "white", size = 0.2) + 
    geom_line( aes(x = x, y = y), color = "red", size = 1)+
    theme_classic()+
    xlab("Standerised Variable for" ~ P[2])
  
  # ==== Plot III ====
  P31=extract.kde(r1)$res %>% mutate(samplesize = 30) %>% 
    mutate(P = sqrt(bw*samplesize)*P3) %>% 
    select(P) %>% 
    mutate(x = seq(min(P), max(P), length.out=length(P))) %>% 
    mutate(y = dnorm(x, mean(P), sd(P))) %>% 
    ggplot(aes(x = P, y = ..density..)) + 
    geom_histogram(bins = 15, fill = "blue", color = "white", size = 0.2) + 
    geom_line( aes(x = x, y = y), color = "red", size = 1)+
    theme_classic()+
    xlab("Standerised Variable for" ~ P[3])
  
  P32=extract.kde(r1)$res %>% mutate(samplesize = 50) %>% 
    mutate(P = sqrt(bw*samplesize)*P3) %>% 
    select(P) %>% 
    mutate(x = seq(min(P), max(P), length.out=length(P))) %>% 
    mutate(y = dnorm(x, mean(P), sd(P))) %>% 
    ggplot(aes(x = P, y = ..density..)) + 
    geom_histogram(bins = 15, fill = "blue", color = "white", size = 0.2) + 
    geom_line( aes(x = x, y = y), color = "red", size = 1)+
    theme_classic()+
    xlab("Standerised Variable for" ~ P[3])
  
  P33=extract.kde(r1)$res %>% mutate(samplesize = 100) %>% 
    mutate(P = sqrt(bw*samplesize)*P3) %>% 
    select(P) %>% 
    mutate(x = seq(min(P), max(P), length.out=length(P))) %>% 
    mutate(y = dnorm(x, mean(P), sd(P))) %>% 
    ggplot(aes(x = P, y = ..density..)) + 
    geom_histogram(bins = 15, fill = "blue", color = "white", size = 0.2) + 
    geom_line( aes(x = x, y = y), color = "red", size = 1)+
    theme_classic()+
    xlab("Standerised Variable for" ~ P[3])
  
  # ==== Plot IV ====
  P41=extract.kde(r1)$res %>% mutate(samplesize = 30) %>% 
    mutate(P = sqrt(bw*samplesize)*P4) %>% 
    select(P) %>% 
    mutate(x = seq(min(P), max(P), length.out=length(P))) %>% 
    mutate(y = dnorm(x, mean(P), sd(P))) %>% 
    ggplot(aes(x = P, y = ..density..)) + 
    geom_histogram(bins = 15, fill = "blue", color = "white", size = 0.2) + 
    geom_line( aes(x = x, y = y), color = "red", size = 1)+
    theme_classic()+
    xlab("Standerised Variable for" ~ P[4])
  
  P42=extract.kde(r1)$res %>% mutate(samplesize = 50) %>% 
    mutate(P = sqrt(bw*samplesize)*P4) %>% 
    select(P) %>% 
    mutate(x = seq(min(P), max(P), length.out=length(P))) %>% 
    mutate(y = dnorm(x, mean(P), sd(P))) %>% 
    ggplot(aes(x = P, y = ..density..)) + 
    geom_histogram(bins = 15, fill = "blue", color = "white", size = 0.2) + 
    geom_line( aes(x = x, y = y), color = "red", size = 1)+
    theme_classic()+
    xlab("Standerised Variable for" ~ P[4])
  
  P43=extract.kde(r1)$res %>% mutate(samplesize = 100) %>% 
    mutate(P = sqrt(bw*samplesize)*P4) %>% 
    select(P) %>% 
    mutate(x = seq(min(P), max(P), length.out=length(P))) %>% 
    mutate(y = dnorm(x, mean(P), sd(P))) %>% 
    ggplot(aes(x = P, y = ..density..)) + 
    geom_histogram(bins = 15, fill = "blue", color = "white", size = 0.2) + 
    geom_line( aes(x = x, y = y), color = "red", size = 1)+
    theme_classic()+
    xlab("Standerised Variable for" ~ P[4])+
    ylim(0, 0.9)
  
  # ==== Plot V ====
  P51=extract.kde(r1)$res %>% mutate(samplesize = 30) %>% 
    mutate(P = sqrt(bw*samplesize)*P5) %>% 
    select(P) %>% 
    mutate(x = seq(min(P), max(P), length.out=length(P))) %>% 
    mutate(y = dnorm(x, mean(P), sd(P))) %>% 
    ggplot(aes(x = P, y = ..density..)) + 
    geom_histogram(bins = 15, fill = "blue", color = "white", size = 0.2) + 
    geom_line( aes(x = x, y = y), color = "red", size = 1)+
    theme_classic()+
    xlab("Standerised Variable for" ~ P[5])
  
  P52=extract.kde(r1)$res %>% mutate(samplesize = 50) %>% 
    mutate(P = sqrt(bw*samplesize)*P5) %>% 
    select(P) %>% 
    mutate(x = seq(min(P), max(P), length.out=length(P))) %>% 
    mutate(y = dnorm(x, mean(P), sd(P))) %>% 
    ggplot(aes(x = P, y = ..density..)) + 
    geom_histogram(bins = 15, fill = "blue", color = "white", size = 0.2) + 
    geom_line( aes(x = x, y = y), color = "red", size = 1)+
    theme_classic()+
    xlab("Standerised Variable for" ~ P[5])
  
  P53=extract.kde(r1)$res %>% mutate(samplesize = 100) %>% 
    mutate(P = sqrt(bw*samplesize)*P5) %>% 
    select(P) %>% 
    mutate(x = seq(min(P), max(P), length.out=length(P))) %>% 
    mutate(y = dnorm(x, mean(P), sd(P))) %>% 
    ggplot(aes(x = P, y = ..density..)) + 
    geom_histogram(bins = 15, fill = "blue", color = "white", size = 0.2) + 
    geom_line( aes(x = x, y = y), color = "red", size = 1)+
    theme_classic()+
    xlab("Standerised Variable for" ~ P[5])
    
  # ==== Plot VI ====
  P61=extract.kde(r1)$res %>% mutate(samplesize = 30) %>% 
    mutate(P = sqrt(bw*samplesize)*P6) %>% 
    select(P) %>% 
    mutate(x = seq(min(P), max(P), length.out=length(P))) %>% 
    mutate(y = dnorm(x, mean(P), sd(P))) %>% 
    ggplot(aes(x = P, y = ..density..)) + 
    geom_histogram(bins = 15, fill = "blue", color = "white", size = 0.2) + 
    geom_line( aes(x = x, y = y), color = "red", size = 1)+
    theme_classic()+
    xlab("Standerised Variable for" ~ P[6])
    
  P62=extract.kde(r1)$res %>% mutate(samplesize = 50) %>% 
    mutate(P = sqrt(bw*samplesize)*P6) %>% 
    select(P) %>% 
    mutate(x = seq(min(P), max(P), length.out=length(P))) %>% 
    mutate(y = dnorm(x, mean(P), sd(P))) %>% 
    ggplot(aes(x = P, y = ..density..)) + 
    geom_histogram(bins = 15, fill = "blue", color = "white", size = 0.2) + 
    geom_line( aes(x = x, y = y), color = "red", size = 1)+
    theme_classic()+
    xlab("Standerised Variable for" ~ P[6])
    
  P63=extract.kde(r1)$res %>% mutate(samplesize = 100) %>% 
    mutate(P = sqrt(bw*samplesize)*P6) %>% 
    select(P) %>% 
    mutate(x = seq(min(P), max(P), length.out=length(P))) %>% 
    mutate(y = dnorm(x, mean(P), sd(P))) %>% 
    ggplot(aes(x = P, y = ..density..)) + 
    geom_histogram(bins = 15, fill = "blue", color = "white", size = 0.2) + 
    geom_line( aes(x = x, y = y), color = "red", size = 1)+
    theme_classic()+
    xlab("Standerised Variable for" ~ P[6])
    
  # ==== Plot VII ====
  P71=extract.kde(r1)$res %>% mutate(samplesize = 30) %>% 
    mutate(P = sqrt(bw*samplesize)*P7) %>% 
    select(P) %>% 
    mutate(x = seq(min(P), max(P), length.out=length(P))) %>% 
    mutate(y = dnorm(x, mean(P), sd(P))) %>% 
    ggplot(aes(x = P, y = ..density..)) + 
    geom_histogram(bins = 15, fill = "blue", color = "white", size = 0.2) + 
    geom_line( aes(x = x, y = y), color = "red", size = 1)+
    theme_classic()+
    xlab("Standerised Variable for" ~ P[7])
    
  P72=extract.kde(r1)$res %>% mutate(samplesize = 50) %>% 
    mutate(P = sqrt(bw*samplesize)*P7) %>% 
    select(P) %>% 
    mutate(x = seq(min(P), max(P), length.out=length(P))) %>% 
    mutate(y = dnorm(x, mean(P), sd(P))) %>% 
    ggplot(aes(x = P, y = ..density..)) + 
    geom_histogram(bins = 15, fill = "blue", color = "white", size = 0.2) + 
    geom_line( aes(x = x, y = y), color = "red", size = 1)+
    theme_classic()+
    xlab("Standerised Variable for" ~ P[7])
    
  P73=extract.kde(r1)$res %>% mutate(samplesize = 100) %>% 
    mutate(P = sqrt(bw*samplesize)*P7) %>% 
    select(P) %>% 
    mutate(x = seq(min(P), max(P), length.out=length(P))) %>% 
    mutate(y = dnorm(x, mean(P), sd(P))) %>% 
    ggplot(aes(x = P, y = ..density..)) + 
    geom_histogram(bins = 15, fill = "blue", color = "white", size = 0.2) + 
    geom_line( aes(x = x, y = y), color = "red", size = 1)+
    theme_classic()+
    xlab("Standerised Variable for" ~ P[7])
   
  # ==== Plot VIII ====
  P81=extract.kde(r1)$res %>% mutate(samplesize = 30) %>% 
    mutate(P = sqrt(bw*samplesize)*P8) %>% 
    select(P) %>% 
    mutate(x = seq(min(P), max(P), length.out=length(P))) %>% 
    mutate(y = dnorm(x, mean(P), sd(P))) %>% 
    ggplot(aes(x = P, y = ..density..)) + 
    geom_histogram(bins = 15, fill = "blue", color = "white", size = 0.2) + 
    geom_line( aes(x = x, y = y), color = "red", size = 1)+
    theme_classic()+
    xlab("Standerised Variable for" ~ P[8])
    
  P82=extract.kde(r1)$res %>% mutate(samplesize = 50) %>% 
    mutate(P = sqrt(bw*samplesize)*P8) %>% 
    select(P) %>% 
    mutate(x = seq(min(P), max(P), length.out=length(P))) %>% 
    mutate(y = dnorm(x, mean(P), sd(P))) %>% 
    ggplot(aes(x = P, y = ..density..)) + 
    geom_histogram(bins = 15, fill = "blue", color = "white", size = 0.2) + 
    geom_line( aes(x = x, y = y), color = "red", size = 1)+
    theme_classic()+
    xlab("Standerised Variable for" ~ P[8])
    
  P83=extract.kde(r1)$res %>% mutate(samplesize = 100) %>% 
    mutate(P = sqrt(bw*samplesize)*P8) %>% 
    select(P) %>% 
    mutate(x = seq(min(P), max(P), length.out=length(P))) %>% 
    mutate(y = dnorm(x, mean(P), sd(P))) %>% 
    ggplot(aes(x = P, y = ..density..)) + 
    geom_histogram(bins = 15, fill = "blue", color = "white", size = 0.2) + 
    geom_line( aes(x = x, y = y), color = "red", size = 1)+
    theme_classic()+
    xlab("Standerised Variable for" ~ P[8])
    
  # ==== Plot IX ====
  P91=extract.kde(r1)$res %>% mutate(samplesize = 30) %>% 
    mutate(P = sqrt(bw*samplesize)*P9) %>% 
    select(P) %>% 
    mutate(x = seq(min(P), max(P), length.out=length(P))) %>% 
    mutate(y = dnorm(x, mean(P), sd(P))) %>% 
    ggplot(aes(x = P, y = ..density..)) + 
    geom_histogram(bins = 15, fill = "blue", color = "white", size = 0.2) + 
    geom_line( aes(x = x, y = y), color = "red", size = 1)+
    theme_classic()+
    xlab("Standerised Variable for" ~ P[9])
    
  P92=extract.kde(r1)$res %>% mutate(samplesize = 50) %>% 
    mutate(P = sqrt(bw*samplesize)*P9) %>% 
    select(P) %>% 
    mutate(x = seq(min(P), max(P), length.out=length(P))) %>% 
    mutate(y = dnorm(x, mean(P), sd(P))) %>% 
    ggplot(aes(x = P, y = ..density..)) + 
    geom_histogram(bins = 15, fill = "blue", color = "white", size = 0.2) + 
    geom_line( aes(x = x, y = y), color = "red", size = 1)+
    theme_classic()+
    xlab("Standerised Variable for" ~ P[9])
    
  P93=
    extract.kde(r1)$res %>% mutate(samplesize = 100) %>% 
    mutate(P = sqrt(bw*samplesize)*P9) %>% 
    select(P) %>% 
    mutate(x = seq(min(P), max(P), length.out=length(P))) %>% 
    mutate(y = dnorm(x, mean(P), sd(P))) %>% 
    ggplot(aes(x = P, y = ..density..)) + 
    geom_histogram(bins = 15, fill = "blue", color = "white", size = 0.2) + 
    geom_line( aes(x = x, y = y), color = "red", size = 1)+
    theme_classic()+
    xlab("Standerised Variable for" ~ P[9])
  
  plot_grid(P11,P12,P13,P21,P22,P23,P31,P32,P33,ncol=3,
            labels = c("n=30", "n=50","n=100"),align="hv",
            hjust=0)
  
  plot_grid(P41,P42,P43,P51,P52,P53,P61,P62,P63,ncol=3,
            labels = c("n=30", "n=50","n=100"),align="hv",
            hjust=0)
  
  plot_grid(P71,P72,P73,P81,P82,P83,P91,P92,P93,ncol=3,
            labels = c("n=30", "n=50","n=100"),align="hv",
            hjust=0)

  
  
  
  
  
