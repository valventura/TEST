library(readxl)
library(dplyr)

setwd("C:/Users/venturasubirav2/claude/TEST/SAN_cell_trajectory_analysis")

# Load raw data
df <- read_xlsx("UPDATED_calcium_analysis_long_format_CORRECTED (1).xlsx")
df <- df[, 1:4]
colnames(df) <- c("Rabbit", "Cell", "Dose", "Freq")

cat("=== RAW DATA ===\n")
cat("Total rows:", nrow(df), "\n")
cat("Unique cells:", length(unique(df$Cell)), "\n\n")

# What FlexMix does: needs Control value AND excludes Washout
flexmix_data <- df %>%
  filter(Dose != "Washout") %>%
  group_by(Cell) %>%
  mutate(control_hz = Freq[Dose == "Control"]) %>%
  filter(!is.na(control_hz)) %>%  # Must have control
  ungroup()

flexmix_cells <- length(unique(flexmix_data$Cell))
cat("=== FLEXMIX CRITERIA ===\n")
cat("Cells with valid Control (excludes Washout):", flexmix_cells, "\n\n")

# What GLMM does
wide <- df %>%
  filter(Dose %in% c("Control", "0.1 uM", "1 uM", "10 uM")) %>%
  tidyr::pivot_wider(names_from = Dose, values_from = Freq)

cat("=== GLMM RAW ===\n")
cat("Total unique cells:", nrow(wide), "\n")
cat("Has Control value:", sum(!is.na(wide$Control)), "\n")
cat("Missing Control (No_Control):", sum(is.na(wide$Control)), "\n\n")

# GLMM classification
DORMANT_THRESHOLD <- 0.1
wide$class <- sapply(1:nrow(wide), function(i) {
  ctrl <- wide$Control[i]
  if (is.na(ctrl)) return("No_Control")
  if (ctrl < DORMANT_THRESHOLD) {
    doses <- c(wide$`0.1 uM`[i], wide$`1 uM`[i], wide$`10 uM`[i])
    if (any(!is.na(doses) & doses > DORMANT_THRESHOLD)) return("Dormant_Activated")
    else return("Permanently_Dormant")
  }
  return("Classical")
})

cat("=== GLMM CLASSIFICATION ===\n")
print(table(wide$class))
cat("\nUsed in GLMM model (Classical + Dormant_Activated):",
    sum(wide$class %in% c("Classical", "Dormant_Activated")), "\n")

# Load actual FlexMix output
flex <- read.csv("outputs_absolute_change/posteriors_absolute_change.csv")
cat("\n=== ACTUAL FLEXMIX OUTPUT ===\n")
cat("Cells in posteriors file:", nrow(flex), "\n")

# Find the difference
glmm_cells <- wide$Cell[wide$class %in% c("Classical", "Dormant_Activated")]
flex_cells <- flex$Cell_Name

cat("\n=== COMPARISON ===\n")
cat("GLMM cells:", length(glmm_cells), "\n")
cat("FlexMix cells:", length(flex_cells), "\n")
cat("In GLMM but not FlexMix:", sum(!glmm_cells %in% flex_cells), "\n")
cat("In FlexMix but not GLMM:", sum(!flex_cells %in% glmm_cells), "\n")
