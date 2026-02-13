library(readxl)
library(tidyverse)
library(flexmix)

setwd("C:/Users/venturasubirav2/claude/TEST/SAN_cell_trajectory_analysis")

# Read and prepare data (same as original analysis)
df <- read_xlsx("UPDATED_calcium_analysis_long_format_CORRECTED (1).xlsx",
                sheet = "calcium_analysis_long_format")
df <- df %>% mutate(`Average (Hz)` = as.numeric(as.character(`Average (Hz)`)))
df <- df %>%
  arrange(`Rabbit Number`, `Cell Name`) %>%
  mutate(Dose = fct_relevel(Dose, "Control", "0.1 uM", "1 uM", "10 uM"))

df_with_control <- df %>%
  filter(Dose != "Washout") %>%
  group_by(`Rabbit Number`, `Cell Name`) %>%
  mutate(
    control_hz = `Average (Hz)`[Dose == "Control"],
    `Absolute Change (Hz)` = `Average (Hz)` - control_hz
  ) %>%
  ungroup()

temp <- df_with_control %>%
  filter(!is.na(`Absolute Change (Hz)`), Dose != "Control") %>%
  mutate(Dose = droplevels(Dose))

# Run FlexMix with k=5 (the optimal)
set.seed(100)
cat("Running FlexMix model (k=5)...\n\n")

model <- flexmix(
  `Absolute Change (Hz)` ~ Dose | `Cell Name`,
  data = temp,
  k = 5,
  control = list(verbose = 0)
)

# Print the summary in the format requested
cat("============================================================\n")
cat("FLEXMIX MODEL SUMMARY - ABSOLUTE CHANGE ANALYSIS\n")
cat("============================================================\n\n")

cat("Call: flexmix(`Absolute Change (Hz)` ~ Dose | `Cell Name`, k = 5)\n\n")

# Get the summary
s <- summary(model)
print(s)

cat("\n\n--- MODEL FIT STATISTICS ---\n")
cat(sprintf("Log-Likelihood: %.2f\n", logLik(model)))
cat(sprintf("AIC: %.2f\n", AIC(model)))
cat(sprintf("BIC: %.2f\n", BIC(model)))
cat(sprintf("ICL: %.2f\n", ICL(model)))
cat(sprintf("Number of observations: %d\n", nrow(temp)))
cat(sprintf("Number of cells: %d\n", length(unique(temp$`Cell Name`))))

cat("\n\n--- COMPONENT PARAMETERS ---\n")
print(parameters(model))

cat("\n\n--- PRIOR PROBABILITIES (mixing proportions) ---\n")
print(prior(model))
