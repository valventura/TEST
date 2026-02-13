# Generate PDF Summary of FlexMix Analysis
library(readxl)
library(tidyverse)
library(flexmix)
library(gridExtra)
library(grid)

setwd("C:/Users/venturasubirav2/claude/TEST/SAN_cell_trajectory_analysis")

# Read and prepare data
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

# Run FlexMix
set.seed(100)
model <- flexmix(
  `Absolute Change (Hz)` ~ Dose | `Cell Name`,
  data = temp,
  k = 5,
  control = list(verbose = 0)
)

# Start PDF
pdf("outputs_absolute_change/FlexMix_Model_Summary.pdf", width = 11, height = 8.5)

# Page 1: Title and Model Summary
grid.newpage()
pushViewport(viewport(layout = grid.layout(10, 1)))

# Title
grid.text("FlexMix Model Summary - Absolute Change Analysis",
          y = 0.95, gp = gpar(fontsize = 20, fontface = "bold"))
grid.text(paste("Analysis Date:", Sys.Date()), y = 0.90, gp = gpar(fontsize = 12))

# Model call
grid.text("Model: Absolute Change (Hz) ~ Dose | Cell Name, k = 5",
          y = 0.83, gp = gpar(fontsize = 14, fontface = "italic"))

# Summary table
s <- summary(model)
prior_vals <- round(prior(model), 3)
sizes <- table(clusters(model))

summary_df <- data.frame(
  Component = paste0("Comp.", 1:5),
  Prior = prior_vals,
  Size = as.numeric(sizes),
  `Pct` = paste0(round(as.numeric(sizes)/sum(sizes)*100, 1), "%")
)

# Create table grob
tt <- tableGrob(summary_df, rows = NULL,
                theme = ttheme_default(
                  core = list(fg_params = list(fontsize = 11)),
                  colhead = list(fg_params = list(fontsize = 12, fontface = "bold"))
                ))

grid.draw(tt)
pushViewport(viewport(x = 0.5, y = 0.55, width = 0.8, height = 0.25))
grid.draw(tt)
popViewport()

# Fit statistics
fit_text <- sprintf(
  "Model Fit Statistics:\n  Log-Likelihood: %.2f\n  AIC: %.2f\n  BIC: %.2f\n  ICL: %.2f\n  Observations: %d\n  Cells: %d",
  logLik(model), AIC(model), BIC(model), ICL(model), nrow(temp), length(unique(temp$`Cell Name`))
)
grid.text(fit_text, x = 0.5, y = 0.28, gp = gpar(fontsize = 12, fontfamily = "mono"))

# Page 2: Parameters
grid.newpage()
grid.text("Component Parameters", y = 0.95, gp = gpar(fontsize = 18, fontface = "bold"))

params <- parameters(model)
params_df <- as.data.frame(round(params, 4))
params_df <- cbind(Parameter = rownames(params_df), params_df)
rownames(params_df) <- NULL

tt2 <- tableGrob(params_df, rows = NULL,
                 theme = ttheme_default(
                   core = list(fg_params = list(fontsize = 10)),
                   colhead = list(fg_params = list(fontsize = 11, fontface = "bold"))
                 ))
pushViewport(viewport(x = 0.5, y = 0.65, width = 0.9, height = 0.4))
grid.draw(tt2)
popViewport()

# Interpretation
interp_text <- "
Interpretation:
- Intercept = predicted change at 0.1 uM (reference dose)
- Negative values = firing rate DECREASES from control
- Positive values = firing rate INCREASES from control
- The component with POSITIVE intercept contains dormant-to-active cells
"
grid.text(interp_text, x = 0.5, y = 0.30, gp = gpar(fontsize = 11))

# Page 3: Population Distribution Plot
grid.newpage()

# Create histogram data
pop_data <- data.frame(
  Population = factor(1:5),
  Count = as.numeric(sizes),
  Pct = round(as.numeric(sizes)/sum(sizes)*100, 1)
)
pop_data$Label <- paste0(pop_data$Count, "\n(", pop_data$Pct, "%)")

p1 <- ggplot(pop_data, aes(x = Population, y = Count, fill = Population)) +
  geom_bar(stat = "identity", color = "black", width = 0.7) +
  geom_text(aes(label = Label), vjust = -0.3, size = 5, fontface = "bold") +
  scale_fill_brewer(palette = "Set1") +
  scale_y_continuous(expand = expansion(mult = c(0, 0.15))) +
  labs(title = "FlexMix Population Distribution (k = 5)",
       subtitle = paste0("Total cells: ", sum(sizes)),
       x = "Population", y = "Number of Cells") +
  theme_minimal(base_size = 14) +
  theme(plot.title = element_text(face = "bold", hjust = 0.5),
        plot.subtitle = element_text(hjust = 0.5),
        legend.position = "none")

print(p1)

# Page 4: Trajectory Plot
grid.newpage()

# Get fitted trajectories
fitted_vals <- fitted(model)
plotting_df <- cbind(temp, as.data.frame(fitted_vals))
colnames(plotting_df)[(ncol(plotting_df)-4):ncol(plotting_df)] <- paste0("Pop_", 1:5)

traj_summary <- plotting_df %>%
  pivot_longer(cols = starts_with("Pop_"), names_to = "Population", values_to = "Predicted") %>%
  mutate(Population = gsub("Pop_", "", Population)) %>%
  group_by(Population, Dose) %>%
  summarise(mean_pred = mean(Predicted), .groups = "drop")

p2 <- ggplot(traj_summary, aes(x = Dose, y = mean_pred, color = Population, group = Population)) +
  geom_hline(yintercept = 0, linetype = "dashed", color = "gray50") +
  geom_line(linewidth = 1.5) +
  geom_point(size = 4) +
  scale_color_brewer(palette = "Set1") +
  labs(title = "Model-Fitted Trajectories by Population",
       subtitle = "Absolute Change from Control (Hz)",
       x = "Carbachol Dose", y = "Predicted Change (Hz)") +
  theme_minimal(base_size = 14) +
  theme(plot.title = element_text(face = "bold", hjust = 0.5),
        plot.subtitle = element_text(hjust = 0.5),
        legend.position = "right")

print(p2)

dev.off()

cat("PDF saved to: outputs_absolute_change/FlexMix_Model_Summary.pdf\n")
