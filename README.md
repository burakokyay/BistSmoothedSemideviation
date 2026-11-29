# Gaussian-Smoothed Mean-Semideviation Portfolios on Borsa İstanbul

Replication code and data for:

Okyay, B. "Smoothed downside risk from short samples: ridge equivalence and risk calibration on Borsa İstanbul." Working paper, Mudanya University.

## Files

| File | What it does |
|---|---|
| `bist30_prices.csv` | Daily adjusted closing prices of 29 BIST-30 stocks used in the paper (2015-01-01 to 2026-11-06). |
| `download_prices.R` | Downloads the same prices from Yahoo Finance and saves `bist30_prices.csv` (only needed if you want a fresh download). |
| `smoothed_msd_backtest_console.R` | Main backtest: smoothed and unsmoothed mean-semideviation portfolios, performance statistics, bootstrap tests, sub-periods (Tables 1 and 2). |
| `benchmarks.R` | Benchmark portfolios: matched ridge, norm-constrained, sample and Ledoit-Wolf minimum variance, 1/N (Tables 3 and 4). |
| `cms_extra.R` | Ridge bound check (Proposition 1), weight distances, risk-forecast calibration, stronger smoothing (Table 5 and Sect. 4.2, 4.5). |
| `make_figures_cms.R` | Figures 1 to 4 in EPS, PDF and PNG. |
| `run_and_check.R` | Runs everything and checks all 288 reported numbers against the fresh results; writes `results/crosscheck_report.csv`. |

Each script runs the ones it depends on, so running the last one runs everything.

## How to run

1. Install R (version 4.0 or later).
2. Put all files in one folder and make it the working directory:
   ```r
   setwd("path/to/this/folder")
   ```
3. Run the whole analysis (about one minute):
   ```r
   source("make_figures_cms.R")
   ```
   To run only part of it, source `smoothed_msd_backtest_console.R`, `benchmarks.R` or `cms_extra.R` instead.

The scripts install the packages `nloptr` and `quadprog` if they are missing. Random numbers use a fixed seed, so results are identical on every run.

## Output

Tables and intermediate results are written to `results/`, figures to `figures_cms/`.

| Paper | File |
|---|---|
| Table 1 | `results/performance_table.csv` |
| Table 2 | `results/bootstrap_tests.csv` |
| Table 3 | `results/benchmark_table.csv` |
| Table 4 | `results/benchmark_bootstrap.csv` |
| Table 5 | `results/calibration_table.csv` |
| Proposition 1 check | `results/ridge_bound_check.csv` |
| Sect. 4.2 weight distances | `results/weight_distance.csv` |
| Sect. 4.5 sub-periods | `results/subperiod_table.csv` |
| Sect. 4.5 stronger smoothing | `results/strong_smoothing_table.csv` |
| Closed form vs numerical integration | `results/closed_form_check.csv` |
| Corrected data points | `results/data_fixes.csv` |
| Figures 1 to 4 | `figures_cms/Fig1` to `Fig4` (.eps, .pdf, .png) |

## Data note

Prices are Yahoo Finance adjusted closes. Yahoo revises its data from time to time, so a fresh download may differ slightly from the file used in the paper. Three single-day moves above 25% in HEKTS are unadjusted bonus issues and are set to zero by the backtest script.

## Contact

Burak Okyay, Department of Business Administration, Faculty of Art and Social Sciences, Mudanya University, Mudanya, Bursa, Türkiye. burak.okyay@mudanya.edu.tr
