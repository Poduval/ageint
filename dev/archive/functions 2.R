#' kde
#' @description function to calculate kernel density
#' 
#' @param n sample size
#' @param r rate, parameter for generating exponential distribution
#' @param bw method for calculating bandwidth, 1: , 2:
#' @param km kernel function, 1:Gaussian, 2: Epanechnikov
#' @param nq default 9, number of quantiles to be considered
#' 
#' @examples 
#' kde(30, 1)
#' kde(100, 2)
#' 
kde <- function(n, r, bw = 1, km = 1, nq = 9) {
  
  # exponential distribution
  X <- rexp(n, r)
  
  # probability density function
  fnt <- function(t) fn(t, X, bw = bw, km = km)
  Fnt <- function(t) Fn(t, X)
  
  # hazard rate
  hnt <- function(t) fnt(t)/(1 - Fnt(t))
  Hnt <- function(t) {
    unlist(lapply(t, function(u) {
    integrate(hnt, 0, u, stop.on.error = FALSE)$value}))
  }

  # Ai function: generating only
  q <- as.numeric(quantile(X, probs = seq(0, 1, length.out = nq + 2)))[2:(nq+1)]
  q * hnt(q)/Hnt(q)
  
  structure(q * hnt(q)/Hnt(q),
            sample_size = n,
            rate = r,
            nq = nq,
            class = "kde")
}

#' fn
#' @description function to calculate prob density function
#' 
#' @param t point of interest
#' @param n sample size for exponential distribution
#' @param r rate, parameter for generating exponential distribution
#' @param bw method for calculating bandwidth, 1: , 2:
#' @param km kernel function, 1:Gaussian, 2:Epanechnikov
#' 
#' @examples 
#' fn(0.3, rexp(30, 1))
#' fn(seq(0, 1, 0.1), rexp(30, 1))
#' 
fn <- function(t, X, bw = 1, km = 1) {
  
  stopifnot(bw %in% 1:2, km %in% 1:2)
  n <- length(X)
  
  # calculating band width
  h <- (bw == 1) * (1.06 * sd(X) * n^(-1/5)) +
       (bw == 2) * (0.9 * min(sd(X), IQR(X)/1.34) * n^(-1/5))
  
  # internal function for single entry of t
  fn_ <- function(t, X, n, h, km = 1) {
    
    # kernel function
    Ku <- function(u) dnorm(u)
    if (km == 2) Ku <- function(u) (abs(u) <= 1) * 0.75 * (1 - u^2)
    
    # pdf calculation
    (1/(n * h)) * sum(Ku((t - X)/h))
  }
  structure(
    unlist(lapply(t, fn_, X, n, h, km)), 
    bw = h, class = "fn")
}

#' Fn
#' @description function to calculate cumulative density function
#' 
#' @param t point of interest
#' @param X random variable
#' 
#' @examples 
#' Fn(1, seq(0, 10, 1))
#' Fn(c(1, 3), seq(0, 10, 1))
#' 
Fn <- function(t, X) {
  Fn_ <- function(t, X) 1/length(X) * sum(X[X <= t])
  unlist(lapply(t, Fn_, X))
}
