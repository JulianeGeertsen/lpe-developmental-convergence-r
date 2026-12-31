# Title: Re-analysis of Lexical Processing Efficiency (Language 0-5 Project)
# Author: Juliane Anne Geertsen
# Date: 2026-04-24 (cleaned for GitHub)
# Description: Longitudinal re-analysis of 19m and 31m LWL accuracy data
#              (Welch's t-test, Pearson correlation, and linear mixed-effects model).

# --- 1. Packages ---
suppressPackageStartupMessages({
  library(tidyverse)
  library(lme4)
  library(lmerTest)
  library(psych)
  library(effectsize)
  library(ggeffects)
  library(Hmisc)
})

# --- 2. Data Loading & Preparation ---
data_path <- file.path("data", "Accuracy.csv")

if (file.exists(data_path)) {
  raw_data <- readr::read_csv(data_path, show_col_types = FALSE)
} else {
  message("data/Accuracy.csv not found. Using a synthetic placeholder dataset for dry-run checks.")
  set.seed(42)
  n_subj <- 67
  base_19m <- pmin(pmax(rnorm(n_subj, mean = 0.63, sd = 0.07), 0.35), 0.85)
  group_tmp <- if_else(base_19m < median(base_19m), "Low", "High")
  delta_tmp <- if_else(group_tmp == "Low", rnorm(n_subj, 0.12, 0.07), rnorm(n_subj, 0.04, 0.06))
  raw_data <- tibble(
    Participant = sprintf("P%03d", seq_len(n_subj)),
    PropToTargetPost19M = base_19m,
    PropToTargetPost31M = pmin(pmax(base_19m + delta_tmp, 0.35), 0.95)
  )
}

# Normalize column names if an exported file has spaces
names(raw_data) <- gsub("\\s+", "", names(raw_data))

analysis_data <- raw_data %>%
  filter(!is.na(PropToTargetPost19M), !is.na(PropToTargetPost31M)) %>%
  mutate(
    Growth = PropToTargetPost31M - PropToTargetPost19M
  )

median_19m <- median(analysis_data$PropToTargetPost19M, na.rm = TRUE)

final_data <- analysis_data %>%
  mutate(
    AccuracyGroup = factor(
      if_else(PropToTargetPost19M < median_19m, "Low", "High"),
      levels = c("Low", "High")
    )
  )

# --- 3. Descriptive Statistics ---
summary(final_data)
print(psych::describe(final_data[c("PropToTargetPost19M", "PropToTargetPost31M", "Growth")]))
print(psych::describeBy(
  final_data[c("PropToTargetPost19M", "PropToTargetPost31M", "Growth")],
  group = final_data$AccuracyGroup
))

group_summary <- final_data %>%
  group_by(AccuracyGroup) %>%
  summarise(
    n = n(),
    mean_19m = mean(PropToTargetPost19M, na.rm = TRUE),
    sd_19m = sd(PropToTargetPost19M, na.rm = TRUE),
    mean_31m = mean(PropToTargetPost31M, na.rm = TRUE),
    sd_31m = sd(PropToTargetPost31M, na.rm = TRUE),
    mean_growth = mean(Growth, na.rm = TRUE),
    sd_growth = sd(Growth, na.rm = TRUE),
    .groups = "drop"
  )
print(group_summary)

# --- 4. Inferential Statistics ---
# Welch two-sample t-test on Growth scores
t_test_results <- t.test(Growth ~ AccuracyGroup, data = final_data, var.equal = FALSE)
print(t_test_results)

# Effect size (eta^2)
eta_sq <- effectsize::t_to_eta2(
  t = t_test_results$statistic,
  df_error = t_test_results$parameter
)
print(eta_sq)

# Rank-order stability (Pearson correlation)
cor_test_results <- cor.test(
  final_data$PropToTargetPost19M,
  final_data$PropToTargetPost31M
)
print(cor_test_results)

# Correlation matrix (Appendix A)
cor_matrix <- Hmisc::rcorr(as.matrix(
  final_data %>% dplyr::select(PropToTargetPost19M, PropToTargetPost31M, Growth)
))
print(cor_matrix$r)
print(cor_matrix$P)

# --- 5. Long Format & Linear Mixed-Effects Model ---
plot_data <- final_data %>%
  dplyr::select(Participant, AccuracyGroup, PropToTargetPost19M, PropToTargetPost31M) %>%
  tidyr::pivot_longer(
    cols = c(PropToTargetPost19M, PropToTargetPost31M),
    names_to = "TimePoint",
    values_to = "Accuracy"
  ) %>%
  mutate(
    TimePoint = factor(
      case_when(
        TimePoint == "PropToTargetPost19M" ~ "19 Months",
        TimePoint == "PropToTargetPost31M" ~ "31 Months"
      ),
      levels = c("19 Months", "31 Months")
    )
  )

model_lmm <- lmerTest::lmer(
  Accuracy ~ TimePoint * AccuracyGroup + (1 | Participant),
  data = plot_data
)
print(summary(model_lmm))

# --- 6. Visualizations ---
dir.create("outputs", showWarnings = FALSE)

palette_groups <- c("Low" = "#E41A1C", "High" = "#377EB8")

# Convergence plot (individual trajectories + group means + 95% CIs)
convergence_plot <- ggplot(plot_data, aes(x = TimePoint, y = Accuracy, color = AccuracyGroup)) +
  geom_line(aes(group = Participant), alpha = 0.2, linewidth = 0.4, color = "grey55") +
  geom_jitter(
    aes(fill = AccuracyGroup),
    width = 0.06,
    height = 0,
    alpha = 0.45,
    size = 1.6,
    shape = 21,
    color = "white"
  ) +
  stat_summary(
    fun.data = mean_cl_boot,
    geom = "errorbar",
    width = 0.12,
    linewidth = 0.9,
    position = position_dodge(width = 0.15)
  ) +
  stat_summary(
    fun = mean,
    geom = "point",
    size = 3.5,
    shape = 23,
    color = "black",
    aes(fill = AccuracyGroup),
    position = position_dodge(width = 0.15)
  ) +
  stat_summary(
    fun = mean,
    geom = "line",
    aes(group = AccuracyGroup),
    linewidth = 1.1,
    position = position_dodge(width = 0.15)
  ) +
  scale_y_continuous(limits = c(0.3, 1.0), breaks = seq(0.3, 1.0, 0.1)) +
  scale_fill_manual(values = palette_groups) +
  scale_color_manual(values = palette_groups) +
  theme_classic() +
  labs(
    title = "Developmental Convergence of Lexical Processing Efficiency",
    subtitle = "Individual trajectories, group means, and 95% CIs",
    x = "Developmental Age",
    y = "Lexical Processing Accuracy (PropToTarget)",
    fill = "Initial 19M Group",
    color = "Initial 19M Group"
  )

ggsave(
  filename = file.path("outputs", "LPE_Convergence_Plot.png"),
  plot = convergence_plot,
  width = 7,
  height = 5,
  units = "in",
  dpi = 300
)

# Stability plot
stability_plot <- ggplot(final_data, aes(x = PropToTargetPost19M, y = PropToTargetPost31M)) +
  geom_abline(intercept = 0, slope = 1, linetype = "dashed", color = "grey65") +
  geom_point(alpha = 0.7, size = 2.4, color = "#4DAF4A") +
  geom_smooth(method = "lm", color = "black", fill = "grey85", linewidth = 0.9) +
  coord_cartesian(xlim = c(0.35, 0.85), ylim = c(0.45, 0.90)) +
  theme_classic() +
  labs(
    title = "Rank-Order Stability of Lexical Processing",
    subtitle = sprintf("Pearson's r = %.2f, p = %.3f", cor_test_results$estimate, cor_test_results$p.value),
    x = "Accuracy at 19 Months (PropToTarget)",
    y = "Accuracy at 31 Months (PropToTarget)"
  )

ggsave(
  filename = file.path("outputs", "LPE_Stability_Plot.png"),
  plot = stability_plot,
  width = 7,
  height = 5,
  units = "in",
  dpi = 300
)

# Growth boxplot
growth_boxplot <- ggplot(final_data, aes(x = AccuracyGroup, y = Growth, fill = AccuracyGroup)) +
  geom_boxplot(outlier.shape = NA, alpha = 0.75, width = 0.5) +
  geom_jitter(width = 0.15, alpha = 0.55, size = 1.6) +
  scale_fill_manual(values = palette_groups) +
  theme_classic() +
  theme(legend.position = "none") +
  labs(
    title = "Comparison of Lexical Processing Growth",
    subtitle = "Growth (19m to 31m) by initial accuracy group",
    x = "Initial Accuracy Group (at 19 Months)",
    y = "Growth Score (Delta Accuracy)"
  )

ggsave(
  filename = file.path("outputs", "LPE_Growth_Boxplot.png"),
  plot = growth_boxplot,
  width = 6.5,
  height = 4.8,
  units = "in",
  dpi = 300
)

# Model-predicted interaction plot (Appendix B)
predictions <- ggeffects::ggpredict(model_lmm, terms = c("TimePoint", "AccuracyGroup"))
interaction_plot <- ggplot(predictions, aes(x = x, y = predicted, color = group, group = group)) +
  geom_line(linewidth = 1.1) +
  geom_point(size = 3.5) +
  geom_ribbon(aes(ymin = conf.low, ymax = conf.high, fill = group), alpha = 0.15, color = NA) +
  scale_color_manual(values = palette_groups) +
  scale_fill_manual(values = palette_groups) +
  theme_classic() +
  theme(legend.position = "bottom") +
  labs(
    title = "Model-Predicted Growth Trajectories",
    subtitle = "Interaction of Time and Initial Accuracy Group",
    x = "Timepoint",
    y = "Predicted Accuracy (PropToTarget)",
    color = "Initial Group",
    fill = "Initial Group"
  )

ggsave(
  filename = file.path("outputs", "LPE_Interaction_Plot.png"),
  plot = interaction_plot,
  width = 6.8,
  height = 4.8,
  units = "in",
  dpi = 300
)