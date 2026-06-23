# kilimo-yield-viz-20260623
# Analysis suite for visualizing historical rainfall patterns and crop yields

# Load required packages (install if missing)
required_packages <- c("ggplot2", "dplyr", "tidyr", "scales", "gridExtra", "lubridate", "corrplot", "RColorBrewer")

for (pkg in required_packages) {
  if (!requireNamespace(pkg, quietly = TRUE)) {
    install.packages(pkg, repos = "https://cloud.r-project.org")
  }
  library(pkg, character.only = TRUE)
}

set.seed(42)

# ── 1. Generate synthetic historical data (1990–2025) ──────────────────────────
years <- 1990:2025
n <- length(years)

rainfall_df <- data.frame(
  year     = years,
  annual_mm = 600 + 80 * sin(seq(0, 4 * pi, length.out = n)) + rnorm(n, 0, 40),
  dry_season_mm = 80 + 20 * sin(seq(pi, 5 * pi, length.out = n)) + rnorm(n, 0, 10),
  wet_season_mm = 520 + 60 * sin(seq(0, 4 * pi, length.out = n)) + rnorm(n, 0, 30)
)

yield_df <- data.frame(
  year   = years,
  maize  = 2.0 + 0.05 * (years - 1990) + 0.4 * sin(seq(0, 4 * pi, length.out = n)) + rnorm(n, 0, 0.15),
  wheat  = 1.5 + 0.04 * (years - 1990) + 0.3 * sin(seq(pi/2, 4.5 * pi, length.out = n)) + rnorm(n, 0, 0.12),
  sorghum= 1.2 + 0.02 * (years - 1990) + 0.25 * sin(seq(pi, 5 * pi, length.out = n)) + rnorm(n, 0, 0.10)
)

# Ensure non-negative values
yield_df$maize   <- pmax(yield_df$maize,   0.5)
yield_df$wheat   <- pmax(yield_df$wheat,   0.3)
yield_df$sorghum <- pmax(yield_df$sorghum, 0.2)
rainfall_df$annual_mm     <- pmax(rainfall_df$annual_mm, 200)
rainfall_df$dry_season_mm <- pmax(rainfall_df$dry_season_mm, 10)
rainfall_df$wet_season_mm <- pmax(rainfall_df$wet_season_mm, 150)

# ── 2. Merge datasets ──────────────────────────────────────────────────────────
combined <- merge(rainfall_df, yield_df, by = "year")

# ── 3. Summary statistics ──────────────────────────────────────────────────────
cat("\n=== Rainfall Summary (mm) ===\n")
print(summary(rainfall_df[, -1]))

cat("\n=== Crop Yield Summary (t/ha) ===\n")
print(summary(yield_df[, -1]))

# ── 4. Plot 1: Annual Rainfall Trend ──────────────────────────────────────────
p1 <- ggplot(rainfall_df, aes(x = year, y = annual_mm)) +
  geom_col(aes(fill = annual_mm), width = 0.7, show.legend = FALSE) +
  geom_smooth(method = "loess", se = TRUE, colour = "#d62728", linewidth = 1, span = 0.4) +
  scale_fill_gradient(low = "#aec7e8", high = "#1f77b4") +
  scale_x_continuous(breaks = seq(1990, 2025, 5)) +
  labs(
    title    = "Annual Rainfall Trend (1990–2025)",
    subtitle = "Bar = observed; red line = LOESS smoother",
    x        = "Year",
    y        = "Rainfall (mm)",
    caption  = "Source: Synthetic demonstration data"
  ) +
  theme_minimal(base_size = 12) +
  theme(plot.title = element_text(face = "bold"))

# ── 5. Plot 2: Crop Yield Trends ──────────────────────────────────────────────
yield_long <- yield_df %>%
  pivot_longer(cols = c(maize, wheat, sorghum), names_to = "crop", values_to = "yield_t_ha")

p2 <- ggplot(yield_long, aes(x = year, y = yield_t_ha, colour = crop, group = crop)) +
  geom_line(linewidth = 1) +
  geom_point(size = 1.8, alpha = 0.7) +
  scale_colour_brewer(palette = "Set1", name = "Crop") +
  scale_x_continuous(breaks = seq(1990, 2025, 5)) +
  labs(
    title    = "Crop Yield Trends (1990–2025)",
    subtitle = "Maize, Wheat, Sorghum",
    x        = "Year",
    y        = "Yield (t/ha)",
    caption  = "Source: Synthetic demonstration data"
  ) +
  theme_minimal(base_size = 12) +
  theme(plot.title = element_text(face = "bold"), legend.position = "bottom")

# ── 6. Plot 3: Rainfall vs Maize Yield Scatter ────────────────────────────────
p3 <- ggplot(combined, aes(x = annual_mm, y = maize, colour = year)) +
  geom_point(size = 2.5) +
  geom_smooth(method = "lm", se = TRUE, colour = "black", linetype = "dashed") +
  scale_colour_viridis_c(name = "Year", option = "plasma") +
  labs(
    title    = "Annual Rainfall vs Maize Yield",
    subtitle = "Each point = one year; dashed = linear fit",
    x        = "Annual Rainfall (mm)",
    y        = "Maize Yield (t/ha)"
  ) +
  theme_minimal(base_size = 12) +
  theme(plot.title = element_text(face = "bold"))

# ── 7. Plot 4: Seasonal Rainfall Split ────────────────────────────────────────
seasonal_long <- rainfall_df %>%
  select(year, dry_season_mm, wet_season_mm) %>%
  pivot_longer(cols = -year, names_to = "season", values_to = "mm") %>%
  mutate(season = recode(season, dry_season_mm = "Dry Season", wet_season_mm = "Wet Season"))

p4 <- ggplot(seasonal_long, aes(x = year, y = mm, fill = season)) +
  geom_area(alpha = 0.75, position = "stack") +
  scale_fill_manual(values = c("Dry Season" = "#ff7f0e", "Wet Season" = "#1f77b4"), name = "Season") +
  scale_x_continuous(breaks = seq(1990, 2025, 5)) +
  labs(
    title    = "Seasonal Rainfall Breakdown (1990–2025)",
    subtitle = "Stacked area: dry- and wet-season contributions",
    x        = "Year",
    y        = "Rainfall (mm)"
  ) +
  theme_minimal(base_size = 12) +
  theme(plot.title = element_text(face = "bold"), legend.position = "bottom")

# ── 8. Correlation matrix ─────────────────────────────────────────────────────
cor_data <- combined[, c("annual_mm", "dry_season_mm", "wet_season_mm", "maize", "wheat", "sorghum")]
colnames(cor_data) <- c("Rain (Ann)", "Rain (Dry)", "Rain (Wet)", "Maize", "Wheat", "Sorghum")
cor_mat <- cor(cor_data, use = "complete.obs")

cat("\n=== Pearson Correlation Matrix ===\n")
print(round(cor_mat, 3))

# ── 9. Linear model: maize ~ annual rainfall ──────────────────────────────────
model <- lm(maize ~ annual_mm, data = combined)
cat("\n=== Linear Model: Maize Yield ~ Annual Rainfall ===\n")
print(summary(model))

# ── 10. Save plots ────────────────────────────────────────────────────────────
dir.create("outputs", showWarnings = FALSE)

ggsave("outputs/01_annual_rainfall_trend.png",  plot = p1, width = 9, height = 5, dpi = 150)
ggsave("outputs/02_crop_yield_trends.png",       plot = p2, width = 9, height = 5, dpi = 150)
ggsave("outputs/03_rainfall_vs_maize.png",       plot = p3, width = 7, height = 5, dpi = 150)
ggsave("outputs/04_seasonal_rainfall.png",       plot = p4, width = 9, height = 5, dpi = 150)

# Correlation heatmap
png("outputs/05_correlation_heatmap.png", width = 700, height = 650, res = 120)
corrplot(cor_mat, method = "color", type = "upper", tl.col = "black",
         addCoef.col = "black", number.cex = 0.8,
         col = colorRampPalette(c("#d73027", "white", "#1a9850"))(200),
         title = "Rainfall–Yield Correlation", mar = c(0, 0, 2, 0))
dev.off()

# Combined dashboard
png("outputs/00_dashboard.png", width = 1400, height = 1000, res = 120)
grid.arrange(p1, p2, p3, p4, ncol = 2,
             top = "Kilimo Yield Viz — Rainfall & Crop Analysis Dashboard")
dev.off()

cat("\nAll plots saved to the 'outputs/' directory.\n")
