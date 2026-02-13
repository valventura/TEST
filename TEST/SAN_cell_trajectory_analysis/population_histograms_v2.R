# ============================================================
# Population Distribution Histograms - CORRECTED
# Shows only populations USED in each analysis
# FlexMix: k=5 populations
# GLMM: k=2 populations (Classical vs Dormant_Activated)
# ============================================================

library(readxl)
library(ggplot2)
library(dplyr)
library(gridExtra)

setwd("C:/Users/venturasubirav2/claude/TEST/SAN_cell_trajectory_analysis")
OUTPUT_DIR <- "outputs_validation"

# ============================================================
# 1. LOAD DATA
# ============================================================

# Load FlexMix posteriors
flexmix_data <- read.csv("outputs_absolute_change/posteriors_absolute_change.csv")

# Load raw data for GLMM classification
df <- read_xlsx("UPDATED_calcium_analysis_long_format_CORRECTED (1).xlsx")
df <- df[, 1:4]
colnames(df) <- c("Rabbit", "Cell", "Dose", "Freq")

# Create wide format
wide <- df %>%
  filter(Dose %in% c("Control", "0.1 uM", "1 uM", "10 uM")) %>%
  tidyr::pivot_wider(names_from = Dose, values_from = Freq)

# GLMM classification
DORMANT_THRESHOLD <- 0.1
glmm_classify <- function(row) {
  ctrl <- as.numeric(row[["Control"]])
  if (is.na(ctrl)) return("No_Control")
  if (ctrl < DORMANT_THRESHOLD) {
    doses <- as.numeric(c(row[["0.1 uM"]], row[["1 uM"]], row[["10 uM"]]))
    if (any(!is.na(doses) & doses > DORMANT_THRESHOLD)) return("Dormant_Activated")
    else return("Permanently_Dormant")
  }
  return("Classical")
}
wide$GLMM_Class <- apply(wide, 1, glmm_classify)

# ============================================================
# 2. FLEXMIX HISTOGRAM (k=5)
# ============================================================

flexmix_summary <- flexmix_data %>%
  filter(!is.na(Assigned_Population)) %>%
  group_by(Assigned_Population) %>%
  summarise(n = n(), .groups = "drop") %>%
  mutate(
    pct = round(100 * n / sum(n), 1),
    label = paste0(n, "\n(", pct, "%)")
  )

total_flexmix <- sum(flexmix_summary$n)

p_flexmix <- ggplot(flexmix_summary, aes(x = factor(Assigned_Population), y = n, fill = factor(Assigned_Population))) +
  geom_bar(stat = "identity", width = 0.7, color = "black") +
  geom_text(aes(label = label), vjust = -0.3, size = 5, fontface = "bold") +
  scale_fill_brewer(palette = "Set1") +
  scale_y_continuous(expand = expansion(mult = c(0, 0.15))) +
  labs(
    title = "FlexMix: k = 5 Populations",
    subtitle = paste0("Data-driven clustering (n = ", total_flexmix, " cells)\nPopulation 3 contains dormant-to-active cells"),
    x = "Population",
    y = "Number of Cells"
  ) +
  theme_minimal(base_size = 14) +
  theme(
    plot.title = element_text(face = "bold", hjust = 0.5, size = 16),
    plot.subtitle = element_text(hjust = 0.5, size = 11),
    legend.position = "none",
    panel.grid.major.x = element_blank()
  )

# ============================================================
# 3. GLMM HISTOGRAM (k=2 - only used populations)
# ============================================================

# Filter to ONLY the 2 populations used in GLMM
glmm_used <- wide %>%
  filter(GLMM_Class %in% c("Classical", "Dormant_Activated"))

glmm_summary <- glmm_used %>%
  group_by(GLMM_Class) %>%
  summarise(n = n(), .groups = "drop") %>%
  mutate(
    pct = round(100 * n / sum(n), 1),
    label = paste0(n, "\n(", pct, "%)"),
    GLMM_Class = factor(GLMM_Class, levels = c("Classical", "Dormant_Activated"))
  )

total_glmm <- sum(glmm_summary$n)

glmm_colors <- c("Classical" = "#3498DB", "Dormant_Activated" = "#E74C3C")

p_glmm <- ggplot(glmm_summary, aes(x = GLMM_Class, y = n, fill = GLMM_Class)) +
  geom_bar(stat = "identity", width = 0.6, color = "black") +
  geom_text(aes(label = label), vjust = -0.3, size = 5, fontface = "bold") +
  scale_fill_manual(values = glmm_colors) +
  scale_y_continuous(expand = expansion(mult = c(0, 0.15))) +
  labs(
    title = "GLMM: k = 2 Populations",
    subtitle = paste0("Biological classification (n = ", total_glmm, " cells)\n31 cells excluded (No_Control + Permanently_Dormant)"),
    x = "Population",
    y = "Number of Cells"
  ) +
  theme_minimal(base_size = 14) +
  theme(
    plot.title = element_text(face = "bold", hjust = 0.5, size = 16),
    plot.subtitle = element_text(hjust = 0.5, size = 11),
    legend.position = "none",
    panel.grid.major.x = element_blank()
  )

# ============================================================
# 4. SAVE PLOTS
# ============================================================

combined <- grid.arrange(p_flexmix, p_glmm, ncol = 2)
ggsave(file.path(OUTPUT_DIR, "population_histograms_k5_vs_k2.png"),
       combined, width = 12, height = 6, dpi = 300)

ggsave(file.path(OUTPUT_DIR, "histogram_flexmix_k5.png"), p_flexmix, width = 7, height = 6, dpi = 300)
ggsave(file.path(OUTPUT_DIR, "histogram_glmm_k2.png"), p_glmm, width = 6, height = 6, dpi = 300)

# ============================================================
# 5. PRINT SUMMARY
# ============================================================

cat("\n============================================================\n")
cat("POPULATION DISTRIBUTION - CORRECTED\n")
cat("============================================================\n\n")

cat("--- FlexMix (k=5 data-driven clusters) ---\n")
cat(sprintf("Total cells in analysis: %d\n\n", total_flexmix))
print(as.data.frame(flexmix_summary %>% select(Assigned_Population, n, pct)))

cat("\n--- GLMM (k=2 biological populations) ---\n")
cat(sprintf("Total cells in analysis: %d\n", total_glmm))
cat(sprintf("Excluded: %d (No_Control: 24, Permanently_Dormant: 7)\n\n", 437 - total_glmm))
print(as.data.frame(glmm_summary %>% select(GLMM_Class, n, pct)))

cat("\n\nKey point: GLMM compares only 2 groups!\n")
cat("  - Classical (active at baseline, decreases with carbachol)\n")
cat("  - Dormant_Activated (silent at baseline, increases with carbachol)\n")

cat("\n\nHistograms saved to:", OUTPUT_DIR, "\n")
