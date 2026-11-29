# Figures for the Computational Management Science version (Springer style):
# sans-serif lettering, line patterns in addition to colour, no titles inside
# figures, files named Fig1..Fig4 in EPS, PDF and PNG (600 dpi).
# Run after benchmarks.R and cms_extra.R (or it will source them).
if (!exists("bench")) source("benchmarks.R")
if (!exists("cal")) source("cms_extra.R")
FIG_DIR <- "figures_cms"; dir.create(FIG_DIR, showWarnings = FALSE)
W_IN <- 6.85                                   # 174 mm single-column width
cols <- c("#1B4F8C", "#C0392B", "#2E8B57", "#7F7F7F", "#8E44AD")

save_fig <- function(name, h, plot_fun) {
  setEPS(); postscript(file.path(FIG_DIR, paste0(name, ".eps")), width = W_IN, height = h,
                       family = "Helvetica"); plot_fun(); dev.off()
  pdf(file.path(FIG_DIR, paste0(name, ".pdf")), width = W_IN, height = h, family = "Helvetica")
  plot_fun(); dev.off()
  png(file.path(FIG_DIR, paste0(name, ".png")), width = W_IN, height = h, units = "in",
      res = 600, family = "sans"); plot_fun(); dev.off()
}
btab <- as.data.frame(btab)
if (exists("tab")) btab <- rbind(btab, tab[!tab$strategy %in% btab$strategy, names(btab)])
getv <- function(key, col) btab[btab$strategy == key, col]

# ---- Fig 1: semideviation and effective N by smoothing level ----------------
fig1 <- function() {
  par(mfrow = c(1, 2), mar = c(4, 4.2, 1, 1), cex = 0.85, las = 1)
  xs <- mults; ltys <- c(1, 2, 3); pchs <- c(16, 17, 15)
  sd_m <- sapply(windows, function(N) 100 * sapply(xs, function(m) getv(sprintf("N%d_s%.2f", N, m), "ann_semidev")))
  en_m <- sapply(windows, function(N) sapply(xs, function(m) getv(sprintf("N%d_s%.2f", N, m), "eff_n")))
  matplot(xs, sd_m, type = "b", lty = ltys, pch = pchs, col = cols[1:3], lwd = 1.5,
          xlab = "Smoothing level (multiple of average volatility)",
          ylab = "Annualized semideviation (%)", ylim = range(sd_m, 100 * getv("EW", "ann_semidev")))
  abline(h = 100 * getv("EW", "ann_semidev"), lty = 4, col = cols[4])
  legend("topright", c("N = 20", "N = 40", "N = 60", "1/N"), lty = c(ltys, 4), pch = c(pchs, NA),
         col = cols[c(1:3, 4)], bty = "n", cex = 0.9)
  mtext("(a)", side = 3, adj = 0, line = 0, cex = 0.9)
  matplot(xs, en_m, type = "b", lty = ltys, pch = pchs, col = cols[1:3], lwd = 1.5,
          xlab = "Smoothing level (multiple of average volatility)",
          ylab = "Effective number of stocks")
  mtext("(b)", side = 3, adj = 0, line = 0, cex = 0.9)
}
save_fig("Fig1", 3.3, fig1)

# ---- Fig 2: risk versus diversification, all methods ------------------------
fig2 <- function() {
  par(mfrow = c(1, 3), mar = c(4, 4.2, 1.2, 0.6), cex = 0.8, las = 1)
  meth <- c("s0.00", "s0.50", "s1.00", "ridge1.00", "norm", "MV", "MV_LW")
  lab  <- c("Unsmoothed", "Smoothed 0.5", "Smoothed 1", "Ridge 1", "Norm-constrained",
            "Min-variance", "Min-variance LW")
  pchs <- c(1, 10, 16, 4, 2, 0, 15); cl <- cols[c(4, 1, 1, 2, 3, 5, 5)]
  cexs <- c(1.3, 1.0, 1.5, 1.5, 1.3, 1.3, 1.5)
  allx <- c(btab$eff_n[btab$strategy != "EW"], 30); ally <- 100 * btab$ann_semidev
  for (N in windows) {
    k <- sprintf("N%d_%s", N, meth)
    x <- sapply(k, getv, "eff_n"); y <- 100 * sapply(k, getv, "ann_semidev")
    plot(x, y, pch = pchs, col = cl, cex = cexs, lwd = 1.3, log = "x",
         xlim = c(3, 32), ylim = range(ally), xlab = "Effective N (log scale)",
         ylab = if (N == 20) "Annualized semideviation (%)" else "")
    points(29, 100 * getv("EW", "ann_semidev"), pch = 8, cex = 1.3, col = cols[4])
    mtext(sprintf("(%s) N = %d", letters[match(N, windows)], N), side = 3, adj = 0, line = 0.1, cex = 0.85)
    if (N == 20) legend("topright", c(lab, "1/N"), pch = c(pchs, 8), col = c(cl, cols[4]),
                        bty = "n", cex = 0.78, pt.cex = 1)
  }
}
save_fig("Fig2", 3.2, fig2)

# ---- Fig 3: calibration of risk forecasts -----------------------------------
fig3 <- function() {
  par(mar = c(4, 13, 1, 1), cex = 0.85, las = 1)
  rows <- c("s0.00", "MV", "MV_LW", "norm", "s1.00", "s1.00_smoothedest")
  lab  <- c("Unsmoothed", "Min-variance", "Min-variance LW",
            "Norm-constrained", "Smoothed 1, sample est.", "Smoothed 1, smoothed est.")
  M <- sapply(windows, function(N) sapply(rows, function(r)
    cal$median_ratio[cal$strategy == sprintf("N%d_%s", N, r)]))
  y <- seq_along(rows); off <- c(-0.2, 0, 0.2); pchs <- c(16, 17, 15)
  plot(NA, xlim = range(c(0.8, M)), ylim = c(0.5, length(rows) + 0.5), yaxt = "n",
       xlab = "Median ratio of realized to estimated semideviation", ylab = "")
  axis(2, at = y, labels = lab, cex.axis = 0.9)
  abline(v = 1, lty = 2, col = cols[4]); abline(h = y, col = "grey90")
  for (j in 1:3) points(M[, j], y + off[j], pch = pchs[j], col = cols[j], cex = 1.2)
  legend("topright", c("N = 20", "N = 40", "N = 60"), pch = pchs, col = cols[1:3],
         bty = "n", cex = 0.9)
}
save_fig("Fig3", 3.2, fig3)

# ---- Fig 4: cumulative wealth, N = 20 ----------------------------------------
fig4 <- function() {
  par(mar = c(3, 4.5, 1, 1), cex = 0.85, las = 1)
  keys <- c("N20_s0.00", "N20_s1.00", "N20_MV_LW", "EW")
  lab  <- c("Unsmoothed", "Smoothed (1)", "Min-variance LW", "1/N")
  allr <- c(results, bench)
  d <- allr[["EW"]]$dates
  Wm <- sapply(keys, function(k) cumprod(1 + allr[[k]]$ret))
  matplot(d, Wm, type = "l", log = "y", lty = c(2, 1, 4, 3), lwd = c(1.4, 1.8, 1.4, 1.4),
          col = cols[c(4, 1, 5, 2)], xaxt = "n", xlab = "", ylab = "Wealth (log scale, start = 1)")
  axis.Date(1, d)
  legend("topleft", lab, lty = c(2, 1, 4, 3), lwd = c(1.4, 1.8, 1.4, 1.4),
         col = cols[c(4, 1, 5, 2)], bty = "n")
}
save_fig("Fig4", 3.2, fig4)
cat("Figures written to", normalizePath(FIG_DIR), "\n")
