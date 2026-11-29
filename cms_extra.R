# Extra analyses for the CMS version: ridge sandwich bound, weight distance,
# risk-forecast calibration. Run after benchmarks.R (uses its objects).
if (!exists("bench")) source("benchmarks.R")

g_fun <- function(a, s) (a^2 + s^2) * pnorm(a / s) + a * s * dnorm(a / s)

# ---- 1. Sandwich bound: V0 + p s^2/2 <= V_sigma <= V0 + (1+p) s^2/2 ----------
bound_rows <- list()
for (N in windows) for (m in mults[-1]) {
  res <- results[[sprintf("N%d_s%.2f", N, m)]]
  for (k in seq_along(res$reb)) {
    t0 <- res$reb[k]; D <- R[(t0 - N):(t0 - 1), ]; w <- res$W[k, ]
    sg <- m * mean(apply(D, 2, sd)); s <- sg * sqrt(sum(w^2))
    a <- -as.vector(sweep(D, 2, colMeans(D)) %*% w)
    V0 <- mean(pmax(a, 0)^2); Vs <- mean(g_fun(a, s)); p <- mean(a >= 0)
    bound_rows[[length(bound_rows) + 1]] <- data.frame(
      N = N, mult = m, p = p, coef = (Vs - V0) / s^2,
      ok = (Vs >= V0 + p * s^2 / 2 - 1e-15) & (Vs <= V0 + (1 + p) * s^2 / 2 + 1e-15),
      sm_est = sqrt(Vs))
  }
}
bnd <- do.call(rbind, bound_rows)
bound_summary <- aggregate(cbind(p, coef, ok) ~ N + mult, bnd, mean)
print(bound_summary)

# ---- 2. Distance between smoothed and matched-ridge weights -------------------
wdist <- do.call(rbind, lapply(windows, function(N) do.call(rbind, lapply(mults[-1], function(m) {
  Ws <- results[[sprintf("N%d_s%.2f", N, m)]]$W
  Wr <- bench[[sprintf("N%d_ridge%.2f", N, m)]]$W
  Wu <- results[[sprintf("N%d_s%.2f", N, 0)]]$W
  data.frame(N = N, mult = m,
             dist_ridge = mean(0.5 * rowSums(abs(Ws - Wr))),
             dist_unsmoothed = mean(0.5 * rowSums(abs(Ws - Wu))))
}))))
print(wdist)

# ---- 3. Calibration of in-sample risk forecasts --------------------------------
realized_month <- function(res) {
  r <- res$ret; ends <- c(res$reb[-1] - 1, res$reb[1] + length(r) - 1)
  sapply(seq_along(res$reb), function(k) semidev(r[(res$reb[k]:ends[k]) - res$reb[1] + 1]))
}
allres <- c(results, bench)
cal_keys <- unlist(lapply(windows, function(N) c(
  sprintf("N%d_s%.2f", N, c(0, 0.5, 1)), sprintf("N%d_ridge%.2f", N, 1),
  sprintf("N%d_norm", N), sprintf("N%d_MV", N), sprintf("N%d_MV_LW", N))))
cal <- do.call(rbind, lapply(cal_keys, function(k) {
  res <- allres[[k]]; rv <- realized_month(res); q <- rv / res$est
  data.frame(strategy = k, median_ratio = median(q), share_under = mean(q > 1),
             mean_abs_log = mean(abs(log(q))))
}))
# forecasts from the smoothed measure itself (sqrt of smoothed semivariance)
for (N in windows) for (m in c(0.5, 1)) {
  res <- results[[sprintf("N%d_s%.2f", N, m)]]
  se <- bnd$sm_est[bnd$N == N & bnd$mult == m]
  q <- realized_month(res) / se
  cal <- rbind(cal, data.frame(strategy = sprintf("N%d_s%.2f_smoothedest", N, m),
                               median_ratio = median(q), share_under = mean(q > 1),
                               mean_abs_log = mean(abs(log(q)))))
}
# forecasts from the ridge objective value sqrt(V0 + 0.5 sigma^2 ||w||^2)
for (N in windows) for (m in c(0.5, 1)) {
  res <- bench[[sprintf("N%d_ridge%.2f", N, m)]]
  est <- sapply(seq_along(res$reb), function(k) {
    t0 <- res$reb[k]; D <- R[(t0 - N):(t0 - 1), ]; w <- res$W[k, ]
    sg <- m * mean(apply(D, 2, sd)); a <- -as.vector(sweep(D, 2, colMeans(D)) %*% w)
    sqrt(mean(pmax(a, 0)^2) + 0.5 * sg^2 * sum(w^2))})
  q <- realized_month(res) / est
  cal <- rbind(cal, data.frame(strategy = sprintf("N%d_ridge%.2f_penalizedest", N, m),
                               median_ratio = median(q), share_under = mean(q > 1),
                               mean_abs_log = mean(abs(log(q)))))
}
cal[, 2:4] <- round(cal[, 2:4], 3)
print(cal)
write.csv(bound_summary, file.path(outdir, "ridge_bound_check.csv"), row.names = FALSE)
write.csv(wdist, file.path(outdir, "weight_distance.csv"), row.names = FALSE)
write.csv(cal, file.path(outdir, "calibration_table.csv"), row.names = FALSE)
save(bnd, bound_summary, wdist, cal, file = file.path(outdir, "cms_extra.RData"))

# ---- 4. Stronger smoothing (robustness): sigma = 2, 4, 8 x average volatility --
strong <- list()
for (N in windows) for (m in c(2, 4, 8)) {
  key <- sprintf("N%d_s%.2f", N, m)
  strong[[key]] <- run_strategy(function(t0) {
    D <- R[(t0 - N):(t0 - 1), ]; sg <- m * mean(apply(D, 2, sd))
    w <- solve_msd(D, sg); list(w = w, est = semidev(as.vector(D %*% w)))})
}
strong_tab <- do.call(rbind, lapply(strong, stats))
strong_tab <- data.frame(strategy = rownames(strong_tab), round(strong_tab, 5), row.names = NULL)
write.csv(strong_tab, file.path(outdir, "strong_smoothing_table.csv"), row.names = FALSE)
print(strong_tab[, c("strategy", "ann_semidev", "ret_vol_net", "eff_n", "avg_turnover")])
save(bnd, bound_summary, wdist, cal, strong_tab, file = file.path(outdir, "cms_extra.RData"))
