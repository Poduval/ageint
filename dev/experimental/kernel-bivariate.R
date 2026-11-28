#' rsPDF2
#' @description Function to calculate bivariate density function 
#' 
#' @param ti point of interest of X
#' @param tj point of interest of Y
#' @param X random variable 1
#' @param Y random variable 2
#' @param bw_method method for calculating bandwidth, 1: , 2:
#' @param km_method kernel function, 1:Gaussian, 2:Epanechnikov
#' @examples 
#' rsPDF2(0.3, 0.2, rexp(30, 1), rexp(30, 2))
#' rsPDF2(0.5, c(0.6, 0.5), rexp(30, 1), rexp(30, 2))
#' rsPDF2(seq(0, 1, 0.1), c(0.6, 0.5), rexp(30, 1), rexp(30, 2))
#' @export
#' @importFrom stats IQR sd dnorm
#' 
rsPDF2 <- function(ti, tj, X, Y, bw_method = 1, km_method = 1) {
  
  stopifnot(bw_method %in% 1:2, km_method %in% 1:2, 
            length(X) == length(Y))
  
  n <- length(X)
  
  # calculating band width
  hi <- (bw_method == 1) * (1.06 * sd(X) * n^(-1/5)) +
    (bw_method == 2) * (0.9 * min(sd(X), IQR(X)/1.34) * n^(-1/5))
  
  hj <- (bw_method == 1) * (1.06 * sd(Y) * n^(-1/5)) +
    (bw_method == 2) * (0.9 * min(sd(Y), IQR(Y)/1.34) * n^(-1/5))
  

  # internal function for single entry of t
  fn_ <- function(ti, tj, X, Y, n, hi, hj, km_method = km_method) {
    # kernel function
    Ku <- function(u) dnorm(u)
    if (km_method == 2) 
      Ku <- function(u) (abs(u) <= 1) * 0.75 * (1 - u^2)
    
    # bi variate pdf calculation
    (1/(n * hi * hj)) * sum(Ku((ti - X)/hi) * Ku((tj - Y)/hj))
  }
  
  df <- expand.grid(tj = tj, ti = ti)
  df <- df[order(df$tj), ]
  rownames(df) <- NULL
  
  df$bPDF <- mapply(
    fn_, tj = df$tj, ti = df$ti, 
    MoreArgs = list(X, Y, n, hi, hj, km_method))
  
  df1 <- cbind.data.frame(
    tj = tj, 
    uPDF = rsPDF(tj, Y, bw_method, km_method)$values)
  
  df$uPDF <- df1$uPDF[match(df$tj, df1$tj)]
  df$cPDF <- df$bPDF/df$uPDF

  structure(list(values = df, bw = list(hi = hi, hj = hj)))
}

#' rsEmpericalKernal2
#' @description Function to generate emperical kernal.
#' @param ti point of interest of X
#' @param tj point of interest of Y
#' @param X random variable 1
#' @param Y random variable 2
#' @param bw_method method for calculating bandwidth, 1: , 2:
#' @param km_method kernel function, 1:Gaussian, 2: Epanechnikov
#' @examples 
#' rsEmpericalKernal2(ti = 0.01, tj = c(0.02, 0.03), 
#' X = rexp(30, 1), Y = rexp(30, 2))
#' rsEmpericalKernal2(ti = c(0.02, 0.03), tj = 0.01, 
#' X = rexp(30, 1), Y = rexp(30, 2))
#' rsEmpericalKernal2(ti = c(0.04, 0.03), tj = c(0.01, 0.02), 
#' X = rexp(30, 1), Y = rexp(30, 2))
#' @export
#' @importFrom stats integrate
#' 
rsEmpericalKernal2 <- function(ti, tj, X, Y, bw_method = 1, km_method = 1) {

  f_ <- function(t) {
    out <- rsPDF2(
      t, tj, X, Y, 
      bw_method = bw_method, 
      km_method = km_method)$values
    
    # pdf 
    ff_ <- function(j) {
      rsPDF2(
        t, j, X, Y, 
        bw_method = bw_method, 
        km_method = km_method)$values$cPDF
    }
    
    # cdf
    F_ <- function(u) {
      integrate(ff_, 0, u, stop.on.error = FALSE)$value
    }
    
    # Ai function
    Fx <- unlist(lapply(out$tj, F_))
    out$Ai <- -(out$ti * ff_(out$ti)/(Fx * log(Fx)))
    return(out)
  }

  # apply f_ for all ti
  out <- do.call(rbind, lapply(ti, f_))
  out <- out[order(out$tj), c("tj", "ti", "Ai")]
  rownames(out) <- NULL

  # band width
  bw <- rsPDF2(
    ti, tj, X, Y, 
    bw_method = bw_method, 
    km_method = km_method)$bw
  
  structure(list(values = out, bw = bw))
}

#' rsEmpericalDensity2
#' @description Function to generate empirical density.
#' @param ti point of interest of X
#' @param tj point of interest of Y
#' @param X random variable 1
#' @param Y random variable 2
#' @param bw_method method for calculating bandwidth, 1: , 2:
#' @param bw_value fixed bandwidth, optional for empirical estimation
#' @examples 
#' rsEmpericalDensity2(ti = 0.5, tj = c(0.06, 0.3), 
#' X = rexp(30, 1), Y = rexp(30, 0.2))
#' rsEmpericalDensity2(ti = c(0.5, 0.75), tj = 0.2, 
#' X = rexp(30, 1), Y = rexp(30, 0.2))
#' rsEmpericalDensity2(ti = c(0.05, 0.75), tj = c(0.06, 0.07), 
#' X = rexp(30, 1), Y = rexp(30, 0.2))
#' @export
#' 
rsEmpericalDensity2 <- function(ti, tj, X, Y, bw_method = 1, bw_values = NULL) {
  
  # Steps to calculate empirical density estimator
  h <- if(is.null(bw_values)) {
    # bw can be obtained for one single entry
    rsPDF2(ti[1], tj[1], X, Y, bw_method = bw_method)$bw
  } else {
    if(class(bw_values) == "list" & all(c("hi", "hj") %in% names(bw_values))) {
      bw_values
    } else  {
      message("--> bw_values are not provided with proper format, calculating internaly ")
      rsPDF2(ti[1], tj[1], X, Y, bw_method = bw_method)$bw
    }
  }
  
  # prepare the intervals for X
  hi_intervals <- seq(0, max(X) + h$hi, h$hi)
  names(hi_intervals) <- 0:(length(hi_intervals) - 1)
  
  LXY <- function(t) {

    Lj <- function(j) {
      XX <- X[Y > j]
      nn <- length(XX)
      Ht1 <- sum(t > hi_intervals) - 1
      Ht2 <- sum(t + h$hi > hi_intervals) - 1
      Ns1 <- sum(hi_intervals[names(hi_intervals) == Ht1] <= XX)
      Ns2 <- sum(hi_intervals[names(hi_intervals) == Ht2] <= XX)
      out <- -t * (Ns1 - Ns2)/(Ns1 * h$hi * log(Ns1/nn))
      ifelse(is.finite(out), out, NA_real_)
    }
    out <- expand.grid(tj = tj, ti = t)
    out$Ai <- unlist(lapply(tj, Lj))
    return(out)
  }
  
  out <- do.call(rbind, lapply(ti, LXY))
  out <- out[order(out$tj), ]
  rownames(out) <- NULL
  
  structure(list(values = out, bw = h))
}

#' rsKDE2
#' @description Function to calculate kernel density.
#' @param ... parameteres of the distribuion to be used
#' @param distribution one of exponential
#' @param bw_method method for calculating bandwidth, 1: , 2:
#' @param bw_value fixed bandwidth, optional for emperical estimation
#' @param km_method kernel function, 1:Gaussian, 2: Epanechnikov
#' @param nq default 9, number of quantiles to be considered, if NULL complete
#' random variable is used for calculation
#' @param input optional input random variable
#' @returns a rsKDE class object
#' @examples 
#' rsKDE2(n = 30, Betax = 1, Betay = 2, nq = 2)
#' rsKDE2(n = 30, nq = 2)
#' @export
#'
rsKDE2 <- function(..., distribution = "biExponential", 
                  bw_method = 1, bw_value = NULL, km_method = 1, nq = 4, 
                  input = NULL) {
  
  # Some validations
  distList <- c("biExponential")
  
  if(!distribution %in% distList)
    stop("distribution method is not available \n")
  
  # Prepare random variable
  if(is.null(input)) {
    XY <- rsCall(..., distribution = distribution)
    X <- XY$x
    Y <- XY$y
  } else {
    if(!all(names(input) %in% c("X", "Y")))
      stop("Input must a named list with: list(X = c(...), Y = c(...))")
    message("Input variable is considered")
    message("Parameters will not be available in the ouput")
    X <- input$X
    Y <- input$Y
  }
  
  # Prepare point of interests
  if(is.null(nq)) {
    qX <- qq <- X
    qY <- Y 
  } else {
    qX <- rsQuantiles(X, nq)
    qY <- rsQuantiles(Y, nq)
    qq <- attr(qX, "probs")
    attributes(qX) <- attributes(qY) <- NULL
  }
  
  # Steps to calculate kernel density estimator
  Lk <- rsEmpericalKernal2(qX, qY, X, Y, bw_method, km_method)
  
  # Steps to calculate empirical density estimator
  Ln <- rsEmpericalDensity2(qX, qY, X, Y, bw_method, bw_value = bw_value)
  
  if (all(is.na(Ln$values$Ai))) 
    message("CAUTION --> Please re-check the band width value provided...\n")
  
  # Prepare Ai (Actual values)
  if(is.null(input)) Ai <- attr(XY, "Ai") else Ai <- NA
  
  # quick validation checks
  if (is.null(bw_value)) stopifnot(attr(Lk, "bw") == attr(Ln, "bw"))
  stopifnot(length(Ln) == length(Lk))
  
  # Assigning bandwidth from kernel estimation
  bw <- Lk$bw
  
  # Final output
  structure(list(Ln = Ln$values, Lk = Lk$values, Ai = Ai),
            params = attr(XY, "params"),
            seed = attr(XY, "seed"),
            bw = bw, nq = nq, probs = qq, class = "rsKDE2")
}

