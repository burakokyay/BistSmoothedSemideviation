# =============================================================================
# Benchmark comparison: Gaussian-smoothed mean-semideviation vs established
# diversification / regularization methods (same data, windows, costs, tests)
#
# HOW TO RUN
#   Put bist30_prices.csv and smoothed_msd_backtest_console.R in your working
#   directory, then:   source("benchmarks.R")
#   Output: results/benchmark_table.csv, results/benchmark_bootstrap.csv
#
# Benchmarks (all long-only, fully invested, monthly rebalance, same windows)
#   RIDGE_x  : mean-semideviation with a ridge penalty matched to smoothing
#              level x:  mu + sqrt( V0 + 0.5 * sigma^2 * ||w||^2 ).
#              This is the "is smoothing just a ridge penalty?" test.
#   NORM     : unsmoothed mean-semideviation with a norm constraint
#              ||w||^2 <= ||w_smooth||^2 (DeMiguel, Garlappi, Nogales & Uppal
#              2009), using the sigma = 1 smoothed portfolio of the same date
#              as the budget -> same concentration, different weights.
#   MV       : sample minimum-variance
#   MV_LW    : minimum-variance with Ledoit-Wolf (2004) shrinkage to identity
#   EW       : 1/N
# =============================================================================

if (!exists("results") || !exists("run_strategy"))
  source("smoothed_msd_backtest_console.R")
if (!requireNamespace("quadprog", quietly = TRUE)) install.packages("quadprog")
library(quadprog)

# ---- objective: ridge-penalized (unsmoothed) mean-semideviation -------------
ridge_obj <- function(w, D, sigma) {
  Dbar <- colMeans(D); C <- sweep(D, 2, Dbar)
  a  <- -as.vector(C %*% w); mu <- -sum(Dbar * w)
  ap <- pmax(a, 0)
  V  <- mean(ap^2) + 0.5 * sigma^2 * sum(w^2)
  dV <- -2 * colMeans(C * ap) + sigma^2 * w
  V  <- max(V, 1e-16)
  list(objective = mu + sqrt(V), gradient = -Dbar + dV / (2 * sqrt(V)))
}

solve_generic <- function(fobj, k, ineq = NULL) {
  opts <- list(algorithm = "NLOPT_LD_SLSQP", xtol_rel = 1e-10,
               ftol_rel = 1e-12, maxeval = 3000)
  res <- nloptr(x0 = rep(1 / k, k), eval_f = fobj,
                lb = rep(0, k), ub = rep(1, k),
                eval_g_eq = function(w) list(constraints = sum(w) - 1,
                                             jacobian = rep(1, k)),
                eval_g_ineq = ineq, opts = opts)
  w <- pmax(res$solution, 0); w / sum(w)
}

# ---- minimum variance (long-only) -------------------------------------------
minvar <- function(S) {
  k <- ncol(S)
  S <- S + diag(1e-10 * mean(diag(S)), k)          # numerical jitter (N < k)
  A <- cbind(rep(1, k), diag(k))
  w <- solve.QP(2 * S, rep(0, k), A, c(1, rep(0, k)), meq = 1)$solution
  w <- pmax(w, 0); w / sum(w)
}

# Ledoit & Wolf (2004, J. Multivariate Analysis): shrink to scaled identity
lw_cov <- function(X) {
  n <- nrow(X); p <- ncol(X)
  X <- sweep(X, 2, colMeans(X))
  S <- crossprod(X) / n
  m <- sum(diag(S)) / p
  d2 <- sum((S - m * diag(p))^2) / p
  b2bar <- sum(apply(X, 1, function(x) sum((tcrossprod(x) - S)^2))) / (n^2 * p)
  b2 <- min(b2bar, d2)
  (b2 / d2) * m * diag(p) + ((d2 - b2) / d2) * S
}

# ---- run benchmarks ----------------------------------------------------------
bench <- list()
for (N in windows) {
  for (m in mults[-1]) {
    key <- sprintf("N%d_ridge%.2f", N, m)
    bench[[key]] <- run_strategy(function(t0) {
      D  <- R[(t0 - N):(t0 - 1), ]
      sg <- m * mean(apply(D, 2, sd))
      w  <- solve_generic(function(w) ridge_obj(w, D, sg), ncol(D))
      list(w = w, est = semidev(as.vector(D %*% w)))
    })
    cat("done", key, "\n")
  }
  Wsm <- results[[sprintf("N%d_s1.00", N)]]$W
  key <- sprintf("N%d_norm", N)
  bench[[key]] <- run_strategy(function(t0) {
    D   <- R[(t0 - N):(t0 - 1), ]
    cap <- sum(Wsm[match(t0, reb_idx), ]^2)
    w <- solve_generic(function(w) msd_obj(w, D, 0), ncol(D),
                       ineq = function(w) list(constraints = sum(w^2) - cap,
                                               jacobian = 2 * w))
    list(w = w, est = semidev(as.vector(D %*% w)))
  })
  cat("done", key, "\n")
  key <- sprintf("N%d_MV", N)
  bench[[key]] <- run_strategy(function(t0) {
    D <- R[(t0 - N):(t0 - 1), ]
    w <- minvar(cov(D)); list(w = w, est = semidev(as.vector(D %*% w)))
  })
  key <- sprintf("N%d_MV_LW", N)
  bench[[key]] <- run_strategy(function(t0) {
    D <- R[(t0 - N):(t0 - 1), ]
    w <- minvar(lw_cov(D)); list(w = w, est = semidev(as.vector(D %*% w)))
  })
  cat("done MV / MV_LW", N, "\n")
}

# ---- table -------------------------------------------------------------------
allres <- c(results, bench)
order_keys <- unlist(lapply(windows, function(N) c(
  sprintf("N%d_s%.2f", N, c(0, 0.5, 1)),
  sprintf("N%d_ridge%.2f", N, c(0.5, 1)),
  sprintf("N%d_norm", N), sprintf("N%d_MV", N), sprintf("N%d_MV_LW", N))))
order_keys <- c(order_keys, "EW")
btab <- do.call(rbind, lapply(allres[order_keys], stats))
btab <- data.frame(strategy = order_keys, round(btab, 5), row.names = NULL)
write.csv(btab, file.path(outdir, "benchmark_table.csv"), row.names = FALSE)
print(btab[, c("strategy", "ann_semidev", "ann_vol", "ret_vol_ratio",
               "ret_vol_net", "max_drawdown", "eff_n", "avg_turnover")])

# ---- paired bootstrap: smoothed (sigma = 0.5, 1) minus each benchmark --------
rows <- list()
for (N in windows) for (sm in c(0.5, 1)) {
  alt <- allres[[sprintf("N%d_s%.2f", N, sm)]]
  for (bk in c(sprintf("N%d_ridge%.2f", N, sm), sprintf("N%d_norm", N),
               sprintf("N%d_MV", N), sprintf("N%d_MV_LW", N), "EW")) {
    a <- alt$ret; b <- allres[[bk]]$ret
    an <- net_returns(alt); bn <- net_returns(allres[[bk]])
    f_sd <- function(i) sqrt(252) * (semidev(a[i]) - semidev(b[i]))
    f_rv <- function(i) sqrt(252) * (mean(an[i]) / sd(an[i]) - mean(bn[i]) / sd(bn[i]))
    d_sd <- apply(BI, 2, f_sd); d_rv <- apply(BI, 2, f_rv)
    rows[[length(rows) + 1]] <- data.frame(
      N = N, smooth = sm, benchmark = sub(sprintf("^N%d_", N), "", bk),
      d_semidev = f_sd(1:Tn),
      p_semidev = 2 * min(mean(d_sd <= 0), mean(d_sd >= 0)),
      d_ret_vol_net = f_rv(1:Tn),
      p_ret_vol = 2 * min(mean(d_rv <= 0), mean(d_rv >= 0)))
  }
}
bboot <- do.call(rbind, rows)
bboot[, 4:7] <- round(bboot[, 4:7], 4)
write.csv(bboot, file.path(outdir, "benchmark_bootstrap.csv"), row.names = FALSE)
print(bboot)
save(bench, btab, bboot, file = file.path(outdir, "benchmarks.RData"))
