# ============================================================
# Simple Population Distribution Histograms
# FlexMix (5 populations) vs GLMM (biological classification)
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
# 2. FLEXMIX HISTOGRAM
# ============================================================

# Calculate counts and percentages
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
  geom_text(aes(label = label), vjust = -0.3, size = 4, fontface = "bold") +
  scale_fill_brewer(palette = "Set1") +
  scale_y_continuous(expand = expansion(mult = c(0, 0.15))) +
  labs(
    title = "FlexMix Population Distribution",
    subtitle = paste0("Data-driven clustering (n = ", total_flexmix, " cells)"),
    x = "FlexMix Population",
    y = "Number of Cells"
  ) +
  theme_minimal(base_size = 14) +
  theme(
    plot.title = element_text(face = "bold", hjust = 0.5),
    plot.subtitle = element_text(hjust = 0.5),
    legend.position = "none",
    panel.grid.major.x = element_blank()
  )

# ============================================================
# 3. GLMM HISTOGRAM
# ============================================================

# Calculate counts and percentages
glmm_summary <- wide %>%
  group_by(GLMM_Class) %>%
  summarise(n = n(), .groups = "drop") %>%
  mutate(
    pct = round(100 * n / sum(n), 1),
    label = paste0(n, "\n(", pct, "%)"),
    GLMM_Class = factor(GLMM_Class, levels = c("Classical", "Dormant_Activated",
                                                 "Permanently_Dormant", "No_Control"))
  )

total_glmm <- sum(glmm_summary$n)

# Color scheme matching biological meaning
glmm_colors <- c(
  "Classical" = "#3498DB",
  "Dormant_Activated" = "#E74C3C",
  "Permanently_Dormant" = "#F39C12",
  "No_Control" = "#95A5A6"
)

p_glmm <- ggplot(glmm_summary, aes(x = GLMM_Class, y = n, fill = GLMM_Class)) +
  geom_bar(stat = "identity", width = 0.7, color = "black") +
  geom_text(aes(label = label), vjust = -0.3, size = 4, fontface = "bold") +
  scale_fill_manual(values = glmm_colors) +
  scale_y_continuous(expand = expansion(mult = c(0, 0.15))) +
  labs(
    title = "GLMM Biological Classification",
    subtitle = paste0("Based on Control Hz threshold (n = ", total_glmm, " cells)"),
    x = "Cell Population",
    y = "Number of Cells"
  ) +
  theme_minimal(base_size = 14) +
  theme(
    plot.title = element_text(face = "bold", hjust = 0.5),
    plot.subtitle = element_text(hjust = 0.5),
    legend.position = "none",
    panel.grid.major.x = element_blank(),
    axis.text.x = element_text(angle = 20, hjust = 1)
  )

# ============================================================
# 4. SAVE PLOTS
# ============================================================

# Combined plot
combined <- grid.arrange(p_flexmix, p_glmm, ncol = 2)
ggsave(file.path(OUTPUT_DIR, "population_histograms_combined.png"),
       combined, width = 14, height = 6, dpi = 300)

# Individual plots
ggsave(file.path(OUTPUT_DIR, "histogram_flexmix.png"), p_flexmix, width = 8, height = 6, dpi = 300)
ggsave(file.path(OUTPUT_DIR, "histogram_glmm.png"), p_glmm, width = 8, height = 6, dpi = 300)

# ============================================================
# 5. PRINT SUMMARY TABLES
# ============================================================

cat("\n============================================================\n")
cat("POPULATION DISTRIBUTION SUMMARY\n")
cat("============================================================\n\n")

cat("--- FlexMix Populations ---\n")
cat(sprintf("Total cells: %d\n\n", total_flexmix))
print(as.data.frame(flexmix_summary %>% select(Assigned_Population, n, pct)))

cat("\n--- GLMM Biological Classification ---\n")
cat(sprintf("Total cells: %d\n\n", total_glmm))
print(as.data.frame(glmm_summary %>% select(GLMM_Class, n, pct)))

cat("\n\nHistograms saved to:", OUTPUT_DIR, "\n")
cat("  - population_histograms_combined.png\n")
cat("  - histogram_flexmix.png\n")
cat("  - histogram_glmm.png\n")
