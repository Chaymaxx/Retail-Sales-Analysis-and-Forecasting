# Rossmann Store Sales: Analysis and Forecasting

End-to-end analysis of 1,115 Rossmann drugstores, from raw data to a 6-week sales forecast, following the CRISP-DM method.

**What is inside**
- EDA and cleaning with a cleaning log
- SQL aggregations with DuckDB (CTEs, window functions)
- Store analysis: Pareto, promotion effect, K-Means segments
- Time patterns: seasonality, weekday and holiday effects
- Forecasting: time-based split, baselines, Ridge, Gradient Boosting, 3 backtests

**Key results**
- Promotions lift daily sales by 39%
- Gradient Boosting reaches 12.8% RMSPE vs 23.6% for the naive baseline

**Links**
- Video: https://youtu.be/s6iWZUbfYlU
- Presentation: https://drive.google.com/file/d/1QdyRUv6fvo8xE1kFxTVhdn_r8OHKu9gq/view?usp=sharing
- Dataset: https://www.kaggle.com/c/rossmann-store-sales

**Run it:** put `train.csv`, `store.csv` and `test.csv` in `data/raw/`, then run `rossmann_analysis.ipynb`.