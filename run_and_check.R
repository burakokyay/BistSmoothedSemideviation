# =============================================================================
# run_and_check.R
# Runs the full analysis in your working directory and cross-checks every
# number reported in the paper's tables against the freshly computed results.
#
# HOW TO USE
#   1. Put these files in one folder:
#        bist30_prices.csv, smoothed_msd_backtest_console.R, benchmarks.R,
#        cms_extra.R, make_figures_cms.R, run_and_check.R
#   2. In R:  setwd("C:/path/to/that/folder")    # or use getwd() to check
#   3. Run:   source("run_and_check.R")
#   Takes about 1-3 minutes. Writes results/, figures_cms/ and
#   results/crosscheck_report.csv.
# =============================================================================

cat("Working directory:", getwd(), "\n")

# ---- 1. Check that all files are present -------------------------------------
needed <- c("bist30_prices.csv", "smoothed_msd_backtest_console.R", "benchmarks.R",
            "cms_extra.R", "make_figures_cms.R")
missing <- needed[!file.exists(needed)]
# If the zip from GitHub/Claude is here but not unpacked, unpack it
if (length(missing) > 0 && file.exists("github_upload.zip")) {
  cat("Unzipping github_upload.zip ...\n"); unzip("github_upload.zip")
  missing <- needed[!file.exists(needed)]
}
# Otherwise ask the user to point to the folder
if (length(missing) > 0 && interactive()) {
  cat("The analysis files are not in", getwd(), "\n",
      "A file window will open: select bist30_prices.csv (or any file in the folder).\n")
  f <- file.choose()
  setwd(dirname(f))
  cat("Working directory set to:", getwd(), "\n")
  if (!file.exists("smoothed_msd_backtest_console.R") && file.exists("github_upload.zip"))
    unzip("github_upload.zip")
  missing <- needed[!file.exists(needed)]
}
if (length(missing) > 0)
  stop("These files are missing from ", getwd(), ": ",
       paste(missing, collapse = ", "),
       "\nFiles here: ", paste(list.files(), collapse = ", "))

# ---- 2. Packages -----------------------------------------------------------------
for (p in c("nloptr", "quadprog"))
  if (!requireNamespace(p, quietly = TRUE)) install.packages(p)

# ---- 3. Run everything (backtest -> benchmarks -> extras -> figures) ---------
rm(list = setdiff(ls(), c("needed")))      # start clean so every step re-runs
t_start <- Sys.time()
source("make_figures_cms.R")
cat(sprintf("\nAnalysis finished in %.1f minutes.\n\n",
            as.numeric(difftime(Sys.time(), t_start, units = "mins"))))

# ---- 4. Values reported in the paper ----------------------------------------------
expected <- read.csv(text = "section,file,keycol,key,column,scale,digits,paper
Table 1,performance_table.csv,strategy,N20_s0.00,ann_semidev,100,1,22.3
Table 1,performance_table.csv,strategy,N20_s0.00,ann_vol,100,1,31.6
Table 1,performance_table.csv,strategy,N20_s0.00,ret_vol_net,1,2,1.29
Table 1,performance_table.csv,strategy,N20_s0.00,eff_n,1,1,3.6
Table 1,performance_table.csv,strategy,N20_s0.00,avg_turnover,100,0,164.0
Table 1,performance_table.csv,strategy,N20_s0.25,ann_semidev,100,1,21.8
Table 1,performance_table.csv,strategy,N20_s0.25,ann_vol,100,1,30.7
Table 1,performance_table.csv,strategy,N20_s0.25,ret_vol_net,1,2,1.3
Table 1,performance_table.csv,strategy,N20_s0.25,eff_n,1,1,4.0
Table 1,performance_table.csv,strategy,N20_s0.25,avg_turnover,100,0,161.0
Table 1,performance_table.csv,strategy,N20_s0.50,ann_semidev,100,1,21.1
Table 1,performance_table.csv,strategy,N20_s0.50,ann_vol,100,1,29.5
Table 1,performance_table.csv,strategy,N20_s0.50,ret_vol_net,1,2,1.33
Table 1,performance_table.csv,strategy,N20_s0.50,eff_n,1,1,4.9
Table 1,performance_table.csv,strategy,N20_s0.50,avg_turnover,100,0,153.0
Table 1,performance_table.csv,strategy,N20_s1.00,ann_semidev,100,1,20.0
Table 1,performance_table.csv,strategy,N20_s1.00,ann_vol,100,1,27.9
Table 1,performance_table.csv,strategy,N20_s1.00,ret_vol_net,1,2,1.36
Table 1,performance_table.csv,strategy,N20_s1.00,eff_n,1,1,7.7
Table 1,performance_table.csv,strategy,N20_s1.00,avg_turnover,100,0,135.0
Table 1,performance_table.csv,strategy,N40_s0.00,ann_semidev,100,1,20.7
Table 1,performance_table.csv,strategy,N40_s0.00,ann_vol,100,1,29.3
Table 1,performance_table.csv,strategy,N40_s0.00,ret_vol_net,1,2,1.46
Table 1,performance_table.csv,strategy,N40_s0.00,eff_n,1,1,4.3
Table 1,performance_table.csv,strategy,N40_s0.00,avg_turnover,100,0,119.0
Table 1,performance_table.csv,strategy,N40_s0.25,ann_semidev,100,1,20.3
Table 1,performance_table.csv,strategy,N40_s0.25,ann_vol,100,1,28.8
Table 1,performance_table.csv,strategy,N40_s0.25,ret_vol_net,1,2,1.46
Table 1,performance_table.csv,strategy,N40_s0.25,eff_n,1,1,4.8
Table 1,performance_table.csv,strategy,N40_s0.25,avg_turnover,100,0,114.0
Table 1,performance_table.csv,strategy,N40_s0.50,ann_semidev,100,1,19.7
Table 1,performance_table.csv,strategy,N40_s0.50,ann_vol,100,1,27.8
Table 1,performance_table.csv,strategy,N40_s0.50,ret_vol_net,1,2,1.48
Table 1,performance_table.csv,strategy,N40_s0.50,eff_n,1,1,5.9
Table 1,performance_table.csv,strategy,N40_s0.50,avg_turnover,100,0,105.0
Table 1,performance_table.csv,strategy,N40_s1.00,ann_semidev,100,1,19.0
Table 1,performance_table.csv,strategy,N40_s1.00,ann_vol,100,1,26.5
Table 1,performance_table.csv,strategy,N40_s1.00,ret_vol_net,1,2,1.48
Table 1,performance_table.csv,strategy,N40_s1.00,eff_n,1,1,9.3
Table 1,performance_table.csv,strategy,N40_s1.00,avg_turnover,100,0,88.0
Table 1,performance_table.csv,strategy,N60_s0.00,ann_semidev,100,1,19.8
Table 1,performance_table.csv,strategy,N60_s0.00,ann_vol,100,1,28.2
Table 1,performance_table.csv,strategy,N60_s0.00,ret_vol_net,1,2,1.5
Table 1,performance_table.csv,strategy,N60_s0.00,eff_n,1,1,4.7
Table 1,performance_table.csv,strategy,N60_s0.00,avg_turnover,100,0,91.0
Table 1,performance_table.csv,strategy,N60_s0.25,ann_semidev,100,1,19.5
Table 1,performance_table.csv,strategy,N60_s0.25,ann_vol,100,1,27.6
Table 1,performance_table.csv,strategy,N60_s0.25,ret_vol_net,1,2,1.5
Table 1,performance_table.csv,strategy,N60_s0.25,eff_n,1,1,5.2
Table 1,performance_table.csv,strategy,N60_s0.25,avg_turnover,100,0,88.0
Table 1,performance_table.csv,strategy,N60_s0.50,ann_semidev,100,1,19.0
Table 1,performance_table.csv,strategy,N60_s0.50,ann_vol,100,1,26.7
Table 1,performance_table.csv,strategy,N60_s0.50,ret_vol_net,1,2,1.5
Table 1,performance_table.csv,strategy,N60_s0.50,eff_n,1,1,6.5
Table 1,performance_table.csv,strategy,N60_s0.50,avg_turnover,100,0,81.0
Table 1,performance_table.csv,strategy,N60_s1.00,ann_semidev,100,1,18.5
Table 1,performance_table.csv,strategy,N60_s1.00,ann_vol,100,1,25.8
Table 1,performance_table.csv,strategy,N60_s1.00,ret_vol_net,1,2,1.47
Table 1,performance_table.csv,strategy,N60_s1.00,eff_n,1,1,10.1
Table 1,performance_table.csv,strategy,N60_s1.00,avg_turnover,100,0,64.0
Table 3,benchmark_table.csv,strategy,N20_ridge0.50,ann_semidev,100,1,21.1
Table 3,benchmark_table.csv,strategy,N20_ridge0.50,ann_vol,100,1,29.7
Table 3,benchmark_table.csv,strategy,N20_ridge0.50,ret_vol_net,1,2,1.31
Table 3,benchmark_table.csv,strategy,N20_ridge0.50,max_drawdown,100,1,-26.5
Table 3,benchmark_table.csv,strategy,N20_ridge0.50,eff_n,1,1,4.8
Table 3,benchmark_table.csv,strategy,N20_ridge0.50,avg_turnover,100,0,154.0
Table 3,benchmark_table.csv,strategy,N20_ridge1.00,ann_semidev,100,1,20.0
Table 3,benchmark_table.csv,strategy,N20_ridge1.00,ann_vol,100,1,28.0
Table 3,benchmark_table.csv,strategy,N20_ridge1.00,ret_vol_net,1,2,1.34
Table 3,benchmark_table.csv,strategy,N20_ridge1.00,max_drawdown,100,1,-27.6
Table 3,benchmark_table.csv,strategy,N20_ridge1.00,eff_n,1,1,7.5
Table 3,benchmark_table.csv,strategy,N20_ridge1.00,avg_turnover,100,0,136.0
Table 3,benchmark_table.csv,strategy,N20_norm,ann_semidev,100,1,19.5
Table 3,benchmark_table.csv,strategy,N20_norm,ann_vol,100,1,27.3
Table 3,benchmark_table.csv,strategy,N20_norm,ret_vol_net,1,2,1.37
Table 3,benchmark_table.csv,strategy,N20_norm,max_drawdown,100,1,-24.8
Table 3,benchmark_table.csv,strategy,N20_norm,eff_n,1,1,7.7
Table 3,benchmark_table.csv,strategy,N20_norm,avg_turnover,100,0,133.0
Table 3,benchmark_table.csv,strategy,N20_MV,ann_semidev,100,1,18.6
Table 3,benchmark_table.csv,strategy,N20_MV,ann_vol,100,1,26.3
Table 3,benchmark_table.csv,strategy,N20_MV,ret_vol_net,1,2,1.4
Table 3,benchmark_table.csv,strategy,N20_MV,max_drawdown,100,1,-25.3
Table 3,benchmark_table.csv,strategy,N20_MV,eff_n,1,1,4.4
Table 3,benchmark_table.csv,strategy,N20_MV,avg_turnover,100,0,146.0
Table 3,benchmark_table.csv,strategy,N20_MV_LW,ann_semidev,100,1,17.6
Table 3,benchmark_table.csv,strategy,N20_MV_LW,ann_vol,100,1,24.7
Table 3,benchmark_table.csv,strategy,N20_MV_LW,ret_vol_net,1,2,1.42
Table 3,benchmark_table.csv,strategy,N20_MV_LW,max_drawdown,100,1,-23.5
Table 3,benchmark_table.csv,strategy,N20_MV_LW,eff_n,1,1,9.4
Table 3,benchmark_table.csv,strategy,N20_MV_LW,avg_turnover,100,0,116.0
Table 3,benchmark_table.csv,strategy,N40_ridge0.50,ann_semidev,100,1,19.7
Table 3,benchmark_table.csv,strategy,N40_ridge0.50,ann_vol,100,1,27.8
Table 3,benchmark_table.csv,strategy,N40_ridge0.50,ret_vol_net,1,2,1.47
Table 3,benchmark_table.csv,strategy,N40_ridge0.50,max_drawdown,100,1,-25.0
Table 3,benchmark_table.csv,strategy,N40_ridge0.50,eff_n,1,1,5.8
Table 3,benchmark_table.csv,strategy,N40_ridge0.50,avg_turnover,100,0,106.0
Table 3,benchmark_table.csv,strategy,N40_ridge1.00,ann_semidev,100,1,19.0
Table 3,benchmark_table.csv,strategy,N40_ridge1.00,ann_vol,100,1,26.6
Table 3,benchmark_table.csv,strategy,N40_ridge1.00,ret_vol_net,1,2,1.48
Table 3,benchmark_table.csv,strategy,N40_ridge1.00,max_drawdown,100,1,-26.3
Table 3,benchmark_table.csv,strategy,N40_ridge1.00,eff_n,1,1,9.1
Table 3,benchmark_table.csv,strategy,N40_ridge1.00,avg_turnover,100,0,89.0
Table 3,benchmark_table.csv,strategy,N40_norm,ann_semidev,100,1,18.7
Table 3,benchmark_table.csv,strategy,N40_norm,ann_vol,100,1,26.2
Table 3,benchmark_table.csv,strategy,N40_norm,ret_vol_net,1,2,1.5
Table 3,benchmark_table.csv,strategy,N40_norm,max_drawdown,100,1,-25.5
Table 3,benchmark_table.csv,strategy,N40_norm,eff_n,1,1,9.3
Table 3,benchmark_table.csv,strategy,N40_norm,avg_turnover,100,0,87.0
Table 3,benchmark_table.csv,strategy,N40_MV,ann_semidev,100,1,17.9
Table 3,benchmark_table.csv,strategy,N40_MV,ann_vol,100,1,25.3
Table 3,benchmark_table.csv,strategy,N40_MV,ret_vol_net,1,2,1.46
Table 3,benchmark_table.csv,strategy,N40_MV,max_drawdown,100,1,-26.8
Table 3,benchmark_table.csv,strategy,N40_MV,eff_n,1,1,5.1
Table 3,benchmark_table.csv,strategy,N40_MV,avg_turnover,100,0,97.0
Table 3,benchmark_table.csv,strategy,N40_MV_LW,ann_semidev,100,1,17.5
Table 3,benchmark_table.csv,strategy,N40_MV_LW,ann_vol,100,1,24.4
Table 3,benchmark_table.csv,strategy,N40_MV_LW,ret_vol_net,1,2,1.45
Table 3,benchmark_table.csv,strategy,N40_MV_LW,max_drawdown,100,1,-24.8
Table 3,benchmark_table.csv,strategy,N40_MV_LW,eff_n,1,1,8.1
Table 3,benchmark_table.csv,strategy,N40_MV_LW,avg_turnover,100,0,83.0
Table 3,benchmark_table.csv,strategy,N60_ridge0.50,ann_semidev,100,1,19.0
Table 3,benchmark_table.csv,strategy,N60_ridge0.50,ann_vol,100,1,26.8
Table 3,benchmark_table.csv,strategy,N60_ridge0.50,ret_vol_net,1,2,1.5
Table 3,benchmark_table.csv,strategy,N60_ridge0.50,max_drawdown,100,1,-27.0
Table 3,benchmark_table.csv,strategy,N60_ridge0.50,eff_n,1,1,6.4
Table 3,benchmark_table.csv,strategy,N60_ridge0.50,avg_turnover,100,0,81.0
Table 3,benchmark_table.csv,strategy,N60_ridge1.00,ann_semidev,100,1,18.5
Table 3,benchmark_table.csv,strategy,N60_ridge1.00,ann_vol,100,1,25.9
Table 3,benchmark_table.csv,strategy,N60_ridge1.00,ret_vol_net,1,2,1.47
Table 3,benchmark_table.csv,strategy,N60_ridge1.00,max_drawdown,100,1,-26.8
Table 3,benchmark_table.csv,strategy,N60_ridge1.00,eff_n,1,1,9.9
Table 3,benchmark_table.csv,strategy,N60_ridge1.00,avg_turnover,100,0,65.0
Table 3,benchmark_table.csv,strategy,N60_norm,ann_semidev,100,1,18.3
Table 3,benchmark_table.csv,strategy,N60_norm,ann_vol,100,1,25.6
Table 3,benchmark_table.csv,strategy,N60_norm,ret_vol_net,1,2,1.47
Table 3,benchmark_table.csv,strategy,N60_norm,max_drawdown,100,1,-26.4
Table 3,benchmark_table.csv,strategy,N60_norm,eff_n,1,1,10.1
Table 3,benchmark_table.csv,strategy,N60_norm,avg_turnover,100,0,63.0
Table 3,benchmark_table.csv,strategy,N60_MV,ann_semidev,100,1,18.0
Table 3,benchmark_table.csv,strategy,N60_MV,ann_vol,100,1,25.5
Table 3,benchmark_table.csv,strategy,N60_MV,ret_vol_net,1,2,1.43
Table 3,benchmark_table.csv,strategy,N60_MV,max_drawdown,100,1,-25.4
Table 3,benchmark_table.csv,strategy,N60_MV,eff_n,1,1,5.5
Table 3,benchmark_table.csv,strategy,N60_MV,avg_turnover,100,0,74.0
Table 3,benchmark_table.csv,strategy,N60_MV_LW,ann_semidev,100,1,17.5
Table 3,benchmark_table.csv,strategy,N60_MV_LW,ann_vol,100,1,24.6
Table 3,benchmark_table.csv,strategy,N60_MV_LW,ret_vol_net,1,2,1.45
Table 3,benchmark_table.csv,strategy,N60_MV_LW,max_drawdown,100,1,-24.3
Table 3,benchmark_table.csv,strategy,N60_MV_LW,eff_n,1,1,7.6
Table 3,benchmark_table.csv,strategy,N60_MV_LW,avg_turnover,100,0,64.0
Table 3,benchmark_table.csv,strategy,EW,ann_semidev,100,1,19.2
Table 3,benchmark_table.csv,strategy,EW,ann_vol,100,1,26.8
Table 3,benchmark_table.csv,strategy,EW,ret_vol_net,1,2,1.34
Table 3,benchmark_table.csv,strategy,EW,max_drawdown,100,1,-33.5
Table 3,benchmark_table.csv,strategy,EW,eff_n,1,1,29.0
Table 3,benchmark_table.csv,strategy,EW,avg_turnover,100,0,6.0
Table 4,benchmark_bootstrap.csv,N|smooth|benchmark,20|1|ridge1.00,d_semidev,100,2,-0.01
Table 4,benchmark_bootstrap.csv,N|smooth|benchmark,20|1|ridge1.00,p_semidev,1,3,0.853
Table 4,benchmark_bootstrap.csv,N|smooth|benchmark,20|1|norm,d_semidev,100,2,0.49
Table 4,benchmark_bootstrap.csv,N|smooth|benchmark,20|1|norm,p_semidev,1,3,0.0
Table 4,benchmark_bootstrap.csv,N|smooth|benchmark,20|1|MV,d_semidev,100,2,1.45
Table 4,benchmark_bootstrap.csv,N|smooth|benchmark,20|1|MV,p_semidev,1,3,0.041
Table 4,benchmark_bootstrap.csv,N|smooth|benchmark,20|1|MV_LW,d_semidev,100,2,2.38
Table 4,benchmark_bootstrap.csv,N|smooth|benchmark,20|1|MV_LW,p_semidev,1,3,0.0
Table 4,benchmark_bootstrap.csv,N|smooth|benchmark,20|1|EW,d_semidev,100,2,0.79
Table 4,benchmark_bootstrap.csv,N|smooth|benchmark,20|1|EW,p_semidev,1,3,0.046
Table 4,benchmark_bootstrap.csv,N|smooth|benchmark,40|1|ridge1.00,d_semidev,100,2,-0.04
Table 4,benchmark_bootstrap.csv,N|smooth|benchmark,40|1|ridge1.00,p_semidev,1,3,0.026
Table 4,benchmark_bootstrap.csv,N|smooth|benchmark,40|1|norm,d_semidev,100,2,0.25
Table 4,benchmark_bootstrap.csv,N|smooth|benchmark,40|1|norm,p_semidev,1,3,0.0
Table 4,benchmark_bootstrap.csv,N|smooth|benchmark,40|1|MV,d_semidev,100,2,1.05
Table 4,benchmark_bootstrap.csv,N|smooth|benchmark,40|1|MV,p_semidev,1,3,0.076
Table 4,benchmark_bootstrap.csv,N|smooth|benchmark,40|1|MV_LW,d_semidev,100,2,1.51
Table 4,benchmark_bootstrap.csv,N|smooth|benchmark,40|1|MV_LW,p_semidev,1,3,0.0
Table 4,benchmark_bootstrap.csv,N|smooth|benchmark,40|1|EW,d_semidev,100,2,-0.27
Table 4,benchmark_bootstrap.csv,N|smooth|benchmark,40|1|EW,p_semidev,1,3,0.336
Table 4,benchmark_bootstrap.csv,N|smooth|benchmark,60|1|ridge1.00,d_semidev,100,2,-0.02
Table 4,benchmark_bootstrap.csv,N|smooth|benchmark,60|1|ridge1.00,p_semidev,1,3,0.071
Table 4,benchmark_bootstrap.csv,N|smooth|benchmark,60|1|norm,d_semidev,100,2,0.17
Table 4,benchmark_bootstrap.csv,N|smooth|benchmark,60|1|norm,p_semidev,1,3,0.0
Table 4,benchmark_bootstrap.csv,N|smooth|benchmark,60|1|MV,d_semidev,100,2,0.5
Table 4,benchmark_bootstrap.csv,N|smooth|benchmark,60|1|MV,p_semidev,1,3,0.302
Table 4,benchmark_bootstrap.csv,N|smooth|benchmark,60|1|MV_LW,d_semidev,100,2,0.98
Table 4,benchmark_bootstrap.csv,N|smooth|benchmark,60|1|MV_LW,p_semidev,1,3,0.005
Table 4,benchmark_bootstrap.csv,N|smooth|benchmark,60|1|EW,d_semidev,100,2,-0.74
Table 4,benchmark_bootstrap.csv,N|smooth|benchmark,60|1|EW,p_semidev,1,3,0.008
Table 5,calibration_table.csv,strategy,N20_s0.00,median_ratio,1,2,1.41
Table 5,calibration_table.csv,strategy,N20_s0.00,mean_abs_log,1,2,0.52
Table 5,calibration_table.csv,strategy,N20_s0.50,median_ratio,1,2,1.34
Table 5,calibration_table.csv,strategy,N20_s0.50,mean_abs_log,1,2,0.46
Table 5,calibration_table.csv,strategy,N20_s1.00,median_ratio,1,2,1.27
Table 5,calibration_table.csv,strategy,N20_s1.00,mean_abs_log,1,2,0.43
Table 5,calibration_table.csv,strategy,N20_ridge1.00,median_ratio,1,2,1.3
Table 5,calibration_table.csv,strategy,N20_ridge1.00,mean_abs_log,1,2,0.43
Table 5,calibration_table.csv,strategy,N20_norm,median_ratio,1,2,1.35
Table 5,calibration_table.csv,strategy,N20_norm,mean_abs_log,1,2,0.46
Table 5,calibration_table.csv,strategy,N20_MV,median_ratio,1,2,1.7
Table 5,calibration_table.csv,strategy,N20_MV,mean_abs_log,1,2,0.65
Table 5,calibration_table.csv,strategy,N20_MV_LW,median_ratio,1,2,1.47
Table 5,calibration_table.csv,strategy,N20_MV_LW,mean_abs_log,1,2,0.54
Table 5,calibration_table.csv,strategy,N40_s0.00,median_ratio,1,2,1.22
Table 5,calibration_table.csv,strategy,N40_s0.00,mean_abs_log,1,2,0.38
Table 5,calibration_table.csv,strategy,N40_s0.50,median_ratio,1,2,1.16
Table 5,calibration_table.csv,strategy,N40_s0.50,mean_abs_log,1,2,0.38
Table 5,calibration_table.csv,strategy,N40_s1.00,median_ratio,1,2,1.09
Table 5,calibration_table.csv,strategy,N40_s1.00,mean_abs_log,1,2,0.38
Table 5,calibration_table.csv,strategy,N40_ridge1.00,median_ratio,1,2,1.1
Table 5,calibration_table.csv,strategy,N40_ridge1.00,mean_abs_log,1,2,0.38
Table 5,calibration_table.csv,strategy,N40_norm,median_ratio,1,2,1.11
Table 5,calibration_table.csv,strategy,N40_norm,mean_abs_log,1,2,0.39
Table 5,calibration_table.csv,strategy,N40_MV,median_ratio,1,2,1.29
Table 5,calibration_table.csv,strategy,N40_MV,mean_abs_log,1,2,0.43
Table 5,calibration_table.csv,strategy,N40_MV_LW,median_ratio,1,2,1.19
Table 5,calibration_table.csv,strategy,N40_MV_LW,mean_abs_log,1,2,0.41
Table 5,calibration_table.csv,strategy,N60_s0.00,median_ratio,1,2,1.12
Table 5,calibration_table.csv,strategy,N60_s0.00,mean_abs_log,1,2,0.34
Table 5,calibration_table.csv,strategy,N60_s0.50,median_ratio,1,2,1.07
Table 5,calibration_table.csv,strategy,N60_s0.50,mean_abs_log,1,2,0.34
Table 5,calibration_table.csv,strategy,N60_s1.00,median_ratio,1,2,1.01
Table 5,calibration_table.csv,strategy,N60_s1.00,mean_abs_log,1,2,0.34
Table 5,calibration_table.csv,strategy,N60_ridge1.00,median_ratio,1,2,1.02
Table 5,calibration_table.csv,strategy,N60_ridge1.00,mean_abs_log,1,2,0.34
Table 5,calibration_table.csv,strategy,N60_norm,median_ratio,1,2,1.03
Table 5,calibration_table.csv,strategy,N60_norm,mean_abs_log,1,2,0.34
Table 5,calibration_table.csv,strategy,N60_MV,median_ratio,1,2,1.12
Table 5,calibration_table.csv,strategy,N60_MV,mean_abs_log,1,2,0.36
Table 5,calibration_table.csv,strategy,N60_MV_LW,median_ratio,1,2,1.11
Table 5,calibration_table.csv,strategy,N60_MV_LW,mean_abs_log,1,2,0.36
Table 5,calibration_table.csv,strategy,N20_s0.50_smoothedest,median_ratio,1,2,1.21
Table 5,calibration_table.csv,strategy,N20_s0.50_smoothedest,mean_abs_log,1,2,0.39
Table 5,calibration_table.csv,strategy,N20_s1.00_smoothedest,median_ratio,1,2,1.0
Table 5,calibration_table.csv,strategy,N20_s1.00_smoothedest,mean_abs_log,1,2,0.35
Table 5,calibration_table.csv,strategy,N40_s0.50_smoothedest,median_ratio,1,2,1.06
Table 5,calibration_table.csv,strategy,N40_s0.50_smoothedest,mean_abs_log,1,2,0.36
Table 5,calibration_table.csv,strategy,N40_s1.00_smoothedest,median_ratio,1,2,0.91
Table 5,calibration_table.csv,strategy,N40_s1.00_smoothedest,mean_abs_log,1,2,0.36
Table 5,calibration_table.csv,strategy,N60_s0.50_smoothedest,median_ratio,1,2,0.97
Table 5,calibration_table.csv,strategy,N60_s0.50_smoothedest,mean_abs_log,1,2,0.33
Table 5,calibration_table.csv,strategy,N60_s1.00_smoothedest,median_ratio,1,2,0.85
Table 5,calibration_table.csv,strategy,N60_s1.00_smoothedest,mean_abs_log,1,2,0.35
Table 5,calibration_table.csv,strategy,N20_ridge0.50_penalizedest,median_ratio,1,2,1.21
Table 5,calibration_table.csv,strategy,N20_ridge0.50_penalizedest,mean_abs_log,1,2,0.4
Table 5,calibration_table.csv,strategy,N20_ridge1.00_penalizedest,median_ratio,1,2,1.02
Table 5,calibration_table.csv,strategy,N20_ridge1.00_penalizedest,mean_abs_log,1,2,0.35
Table 5,calibration_table.csv,strategy,N40_ridge0.50_penalizedest,median_ratio,1,2,1.06
Table 5,calibration_table.csv,strategy,N40_ridge0.50_penalizedest,mean_abs_log,1,2,0.36
Table 5,calibration_table.csv,strategy,N40_ridge1.00_penalizedest,median_ratio,1,2,0.92
Table 5,calibration_table.csv,strategy,N40_ridge1.00_penalizedest,mean_abs_log,1,2,0.36
Table 5,calibration_table.csv,strategy,N60_ridge0.50_penalizedest,median_ratio,1,2,0.98
Table 5,calibration_table.csv,strategy,N60_ridge0.50_penalizedest,mean_abs_log,1,2,0.33
Table 5,calibration_table.csv,strategy,N60_ridge1.00_penalizedest,median_ratio,1,2,0.85
Table 5,calibration_table.csv,strategy,N60_ridge1.00_penalizedest,mean_abs_log,1,2,0.35
Table 2,bootstrap_tests.csv,N|mult,20|0.25,d_semidev,100,2,-0.53
Table 2,bootstrap_tests.csv,N|mult,20|0.25,p_ret_vol_two_sided,1,2,0.8
Table 2,bootstrap_tests.csv,N|mult,20|0.5,d_semidev,100,2,-1.23
Table 2,bootstrap_tests.csv,N|mult,20|0.5,p_ret_vol_two_sided,1,2,0.55
Table 2,bootstrap_tests.csv,N|mult,20|1,d_semidev,100,2,-2.28
Table 2,bootstrap_tests.csv,N|mult,20|1,p_ret_vol_two_sided,1,2,0.53
Table 2,bootstrap_tests.csv,N|mult,40|0.25,d_semidev,100,2,-0.36
Table 2,bootstrap_tests.csv,N|mult,40|0.25,p_ret_vol_two_sided,1,2,0.89
Table 2,bootstrap_tests.csv,N|mult,40|0.5,d_semidev,100,2,-1.0
Table 2,bootstrap_tests.csv,N|mult,40|0.5,p_ret_vol_two_sided,1,2,0.85
Table 2,bootstrap_tests.csv,N|mult,40|1,d_semidev,100,2,-1.73
Table 2,bootstrap_tests.csv,N|mult,40|1,p_ret_vol_two_sided,1,2,0.95
Table 2,bootstrap_tests.csv,N|mult,60|0.25,d_semidev,100,2,-0.33
Table 2,bootstrap_tests.csv,N|mult,60|0.25,p_ret_vol_two_sided,1,2,0.83
Table 2,bootstrap_tests.csv,N|mult,60|0.5,d_semidev,100,2,-0.82
Table 2,bootstrap_tests.csv,N|mult,60|0.5,p_ret_vol_two_sided,1,2,0.88
Table 2,bootstrap_tests.csv,N|mult,60|1,d_semidev,100,2,-1.29
Table 2,bootstrap_tests.csv,N|mult,60|1,p_ret_vol_two_sided,1,2,0.67
Sect. 4.2,weight_distance.csv,N|mult,20|0.25,dist_ridge,100,1,1.9
Sect. 4.2,weight_distance.csv,N|mult,20|0.5,dist_ridge,100,1,3.5
Sect. 4.2,weight_distance.csv,N|mult,20|1,dist_ridge,100,1,4.1
Sect. 4.2,weight_distance.csv,N|mult,40|0.25,dist_ridge,100,1,1.4
Sect. 4.2,weight_distance.csv,N|mult,40|0.5,dist_ridge,100,1,2.5
Sect. 4.2,weight_distance.csv,N|mult,40|1,dist_ridge,100,1,3.2
Sect. 4.2,weight_distance.csv,N|mult,60|0.25,dist_ridge,100,1,1.2
Sect. 4.2,weight_distance.csv,N|mult,60|0.5,dist_ridge,100,1,2.2
Sect. 4.2,weight_distance.csv,N|mult,60|1,dist_ridge,100,1,2.8
Prop. 1,ridge_bound_check.csv,N|mult,20|0.25,ok,1,0,1.0
Prop. 1,ridge_bound_check.csv,N|mult,40|0.25,ok,1,0,1.0
Prop. 1,ridge_bound_check.csv,N|mult,60|0.25,ok,1,0,1.0
Prop. 1,ridge_bound_check.csv,N|mult,20|0.5,ok,1,0,1.0
Prop. 1,ridge_bound_check.csv,N|mult,40|0.5,ok,1,0,1.0
Prop. 1,ridge_bound_check.csv,N|mult,60|0.5,ok,1,0,1.0
Prop. 1,ridge_bound_check.csv,N|mult,20|1,ok,1,0,1.0
Prop. 1,ridge_bound_check.csv,N|mult,40|1,ok,1,0,1.0
Prop. 1,ridge_bound_check.csv,N|mult,60|1,ok,1,0,1.0", stringsAsFactors = FALSE)

# ---- 5. Compare --------------------------------------------------------------------
lookup <- function(file, keycol, key, column) {
  d <- read.csv(file.path("results", file), stringsAsFactors = FALSE)
  if (keycol == "strategy") {
    v <- d[d$strategy == key, column]
  } else {
    k <- strsplit(key, "|", fixed = TRUE)[[1]]
    cols <- strsplit(keycol, "|", fixed = TRUE)[[1]]
    sel <- rep(TRUE, nrow(d))
    for (i in seq_along(cols)) {
      x <- d[[cols[i]]]
      sel <- sel & if (is.numeric(x)) abs(x - as.numeric(k[i])) < 1e-9 else x == k[i]
    }
    v <- d[sel, column]
  }
  if (length(v) != 1) NA else as.numeric(v)
}

expected$computed <- mapply(function(f, kc, k, col, sc, dg)
  round(lookup(f, kc, k, col) * sc, dg),
  expected$file, expected$keycol, expected$key, expected$column,
  expected$scale, expected$digits)
expected$diff  <- expected$computed - expected$paper
expected$match <- !is.na(expected$computed) &
                  abs(expected$diff) <= 10^(-expected$digits) + 1e-9   # allow 1 unit in last digit

write.csv(expected, file.path("results", "crosscheck_report.csv"), row.names = FALSE)

# ---- 6. Report ---------------------------------------------------------------------
cat("================ CROSS-CHECK AGAINST THE PAPER ================\n")
summ <- aggregate(match ~ section, expected, function(x) c(checked = length(x), matched = sum(x)))
summ <- data.frame(section = summ$section, checked = summ$match[, 1], matched = summ$match[, 2])
print(summ, row.names = FALSE)
n_bad <- sum(!expected$match)
if (n_bad == 0) {
  cat(sprintf("\nALL %d VALUES MATCH THE PAPER.\n", nrow(expected)))
} else {
  cat(sprintf("\n%d of %d values differ from the paper:\n", n_bad, nrow(expected)))
  print(expected[!expected$match, c("section", "key", "column", "paper", "computed", "diff")],
        row.names = FALSE)
  cat("\nSmall differences in the last digit can come from a different R or package\n",
      "version. Large differences usually mean a different price file.\n")
}
cat("\nFull report: results/crosscheck_report.csv\n")
cat("Figures:     figures_cms/Fig1-Fig4 (.eps, .pdf, .png)\n")
