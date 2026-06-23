# kilimo-yield-viz-20260623

## Rainfall Patterns & Crop Yield Visualization Suite

An R-based analysis suite that ingests historical (or synthetic) rainfall and crop-yield data, produces a rich set of diagnostic visualisations, computes correlation statistics, and fits a simple linear model relating precipitation to maize output.

---

## Features

- **Annual Rainfall Trend** — bar chart with LOESS smoother (1990–2025)
- **Crop Yield Trends** — multi-line chart for Maize, Wheat, and Sorghum
- **Rainfall vs Maize Yield** — scatter plot with linear regression overlay and year colour scale
- **Seasonal Rainfall Breakdown** — stacked area chart (dry vs wet season)
- **Correlation Heatmap** — Pearson correlations between all rainfall and yield variables
- **Dashboard PNG** — 2 × 2 combined panel saved automatically
- **Summary statistics** printed to console for both rainfall and yield datasets
- **Linear model** summary (maize yield ~ annual rainfall) printed to console

---

## Installation

### Prerequisites

- R ≥ 4.1.0  
- Internet access on first run (packages auto-installed via CRAN)

### Required R Packages

The script will install any missing packages automatically:

```
ggplot2, dplyr, tidyr, scales, gridExtra, lubridate, corrplot, RColorBrewer
```

Or install manually:

```r
install.packages(c("ggplot2", "dplyr", "tidyr", "scales",
                   "gridExtra", "lubridate", "corrplot", "RColorBrewer"))
```

---

## Usage

### From the R console

```r
source("analysis.R")
```

### From the command line

```bash
Rscript analysis.R
```

### Output

All plots are written to the `outputs/` directory (created automatically):

| File | Description |
|---|---|
| `00_dashboard.png` | 2 × 2 combined panel |
| `01_annual_rainfall_trend.png` | Annual rainfall bar + LOESS |
| `02_crop_yield_trends.png` | Multi-crop yield lines |
| `03_rainfall_vs_maize.png` | Scatter with linear fit |
| `04_seasonal_rainfall.png` | Dry / wet season area chart |
| `05_correlation_heatmap.png` | Pearson correlation matrix |

Summary statistics and the linear model output are printed to the console.

---

## Project Structure

```
kilimo-yield-viz-20260623/
├── analysis.R        # Main analysis script
├── outputs/          # Generated plots (auto-created)
├── README.md
└── .gitignore
```

---

## Customisation

To use real data, replace the synthetic data block (Section 1) with a call to `read.csv()` or another data ingestion method. The expected column names are:

**rainfall_df**: `year`, `annual_mm`, `dry_season_mm`, `wet_season_mm`  
**yield_df**: `year`, `maize`, `wheat`, `sorghum` (values in t/ha)

---

## License

MIT License

Copyright (c) 2026 kilimo-yield-viz contributors

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.
