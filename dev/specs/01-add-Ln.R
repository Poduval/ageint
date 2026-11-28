n <- 30
r <- 1
set.seed(12345)
X <- rexp(n, r)
h <- .4969313 
h_intervals <- seq(0, max(X) + h, h)
names(h_intervals) <- 0:(length(h_intervals) - 1)

h_intervals
(Ns <- unlist(lapply(h_intervals, function(l) sum(l <= X))))

(Ih <- unlist(lapply(q, function(t) (sum(t > h_intervals) - 1))))


Ln <- -q * (Ns - Ns(t + h))/(Ns * h * log(Ns/N))