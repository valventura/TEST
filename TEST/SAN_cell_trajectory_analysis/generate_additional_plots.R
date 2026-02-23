# ============================================================
# Additional Figures for the Report:
#   1. Posterior probability of cluster assignments by rabbit
#   2. Distribution of cell populations across rabbits
# ============================================================

library(flexmix)
library(dplyr)
library(tidyr)
library(readxl)
library(ggplot2)
library(gridExtra)

OUTPUT_DIR <- "outputs_FlexMix_OptionA"

# ============================================================
# 1. LOAD DATA & REFIT MODEL
# ============================================================
DATA_PATH <- "UPDATED_calcium_analysis_long_format_CORRECTED (1).xlsx"

df <- read_excel(DATA_PATH, sheet = "calcium_analysis_long_format")
df <- df[, 1:4]
colnames(df) <- c("Rabbit", "Cell", "Dose", "Freq")
df$Freq <- as.numeric(as.character(df$Freq))
df$Rabbit <- as.factor(df$Rabbit)
df$Cell   <- as.factor(df$Cell)
df$Dose   <- factor(df$Dose, levels = c("Control", "0.1 uM", "1 uM", "10 uM", "Washout"))

# Wide format for classification
wide <- df %>%
  select(Rabbit, Cell, Dose, Freq) %>%
  pivot_wider(names_from = Dose, values_from = Freq)

DORMANT_THRESHOLD <- 0.1
SUSTAINED_THRESHOLD <- 0.50

# 3-population classification
classify_3pop <- function(row) {
  ctrl <- as.numeric(row[["Control"]])
  if (is.na(ctrl)) return("No_Control")
  if (ctrl < DORMANT_THRESHOLD) {
    doses <- as.numeric(c(row[["0.1 uM"]], row[["1 uM"]], row[["10 uM"]]))
    doses_clean <- doses[!is.na(doses)]
    if (length(doses_clean) == 0 || max(doses_clean) <= DORMANT_THRESHOLD) return("Permanently_Dormant")
    peak_rate <- max(doses_clean)
    doses_10 <- as.numeric(row[["10 uM"]])
    doses_1  <- as.numeric(row[["1 uM"]])
    highest <- ifelse(!is.na(doses_10), doses_10, ifelse(!is.na(doses_1), doses_1, NA))
    if (!is.na(highest) && highest >= SUSTAINED_THRESHOLD * peak_rate) return("DA_Sustained")
    return("DA_Transient")
  }
  return("Classical")
}
wide$Pop_3 <- apply(wide, 1, classify_3pop)

# Prepare delta dataset
ctrl_vals <- df %>% filter(Dose == "Control") %>% select(Cell, Control_Freq = Freq)
df <- df %>% left_join(ctrl_vals, by = "Cell")
df <- df %>% left_join(wide %>% select(Cell, Rabbit, Pop_3), by = "Cell", suffix = c("", ".wide"))

df_delta <- df %>%
  filter(!is.na(Control_Freq)) %>%
  filter(Pop_3 %in% c("Classical", "DA_Sustained", "DA_Transient")) %>%  # Exclude Permanently_Dormant (match ANOVA)
  filter(Dose %in% c("0.1 uM", "1 uM", "10 uM")) %>%
  filter(!is.na(Freq)) %>%
  mutate(
    delta_freq = Freq - Control_Freq,
    Cell_Name = as.character(Cell),
    Dose = droplevels(Dose),
    Was_Firing = as.numeric(Control_Freq > 0)
  )

cat("Data ready:", nrow(df_delta), "obs,", length(unique(df_delta$Cell)), "cells\n")

# Refit FlexMix k=5
set.seed(42)
cat("Fitting FlexMix k=5...\n")
model_k5 <- stepFlexmix(
  delta_freq ~ Dose | Cell_Name,
  data = df_delta,
  k = 5,
  nrep = 10,
  concomitant = FLXPmultinom(~ Was_Firing),
  control = list(iter.max = 300)
)

post <- posterior(model_k5)
df_delta$Cluster <- apply(post, 1, which.max)
df_delta$Max_Posterior <- apply(post, 1, max)

# Identify the DA cluster
cluster_ctrl <- df_delta %>%
  group_by(Cluster) %>%
  summarise(mean_ctrl = mean(Control_Freq), .groups = "drop")
da_cluster <- cluster_ctrl$Cluster[which.min(cluster_ctrl$mean_ctrl)]
cat("DA cluster:", da_cluster, "\n")

# Cell-level info
cell_info <- df_delta %>%
  group_by(Cell) %>%
  summarise(
    Rabbit = first(Rabbit),
    Cluster = first(Cluster),
    Mean_Posterior = mean(Max_Posterior),
    Control_Freq = first(Control_Freq),
    Pop_3 = first(Pop_3),
    .groups = "drop"
  )


# ============================================================
# FIGURE A: Posterior Probability by Rabbit
# ============================================================
cat("Creating posterior probability plot...\n")

# Label clusters meaningfully
cluster_labels <- cell_info %>%
  group_by(Cluster) %>%
  summarise(mean_ctrl = mean(Control_Freq), n = n(), .groups = "drop") %>%
  arrange(Cluster) %>%
  mutate(Label = ifelse(Cluster == da_cluster,
                        paste0("Cl.", Cluster, " (Reserve)"),
                        paste0("Cl.", Cluster)))

cell_info <- cell_info %>%
  left_join(cluster_labels %>% select(Cluster, Label), by = "Cluster")

# Order rabbits by number of cells
rabbit_order <- cell_info %>%
  group_by(Rabbit) %>%
  summarise(n = n(), .groups = "drop") %>%
  arrange(desc(n))
cell_info$Rabbit <- factor(cell_info$Rabbit, levels = rabbit_order$Rabbit)

p_post <- ggplot(cell_info, aes(x = Rabbit, y = Mean_Posterior, color = Label)) +
  geom_jitter(width = 0.25, height = 0, size = 2.5, alpha = 0.7) +
  geom_hline(yintercept = 0.9, linetype = "dashed", color = "grey40", linewidth = 0.5) +
  geom_hline(yintercept = 0.75, linetype = "dotted", color = "red", linewidth = 0.5) +
  annotate("text", x = 1, y = 0.91, label = "90% confidence", hjust = 0,
           size = 3, color = "grey40") +
  annotate("text", x = 1, y = 0.76, label = "75% threshold", hjust = 0,
           size = 3, color = "red") +
  scale_color_manual(values = c(
    setNames(c("#3498DB", "#E74C3C", "#2ECC71", "#F39C12", "#9B59B6",
               "#1ABC9C", "#E67E22", "#34495E"),
             paste0("Cl.", 1:8)),
    setNames("#9B59B6", paste0("Cl.", da_cluster, " (Reserve)"))
  )) +
  labs(x = "Rabbit", y = "Mean Posterior Probability",
       title = "FlexMix Cluster Assignment Confidence by Rabbit",
       subtitle = "Each dot = one cell; higher = more confident assignment",
       color = "Cluster") +
  theme_minimal(base_size = 12) +
  theme(
    plot.title = element_text(face = "bold"),
    axis.text.x = element_text(angle = 45, hjust = 1, size = 8),
    legend.position = "right"
  ) +
  ylim(0.35, 1.02)

ggsave(file.path(OUTPUT_DIR, "FlexMix_posterior_by_rabbit.png"), p_post,
       width = 14, height = 6, dpi = 300)
cat("Saved: FlexMix_posterior_by_rabbit.png\n")


# ============================================================
# FIGURE B: Cell Population Distribution Across Rabbits
# (Using biological 3-pop classification)
# ============================================================
cat("Creating population distribution plot...\n")

# Use wide data for ALL cells (not just those in FlexMix)
pop_by_rabbit <- wide %>%
  filter(Pop_3 %in% c("Classical", "DA_Sustained", "DA_Transient", "Permanently_Dormant")) %>%
  group_by(Rabbit, Pop_3) %>%
  summarise(n = n(), .groups = "drop") %>%
  group_by(Rabbit) %>%
  mutate(
    total = sum(n),
    proportion = n / total
  ) %>%
  ungroup()

# Order rabbits by total cells
rabbit_order2 <- pop_by_rabbit %>%
  group_by(Rabbit) %>%
  summarise(total = first(total), .groups = "drop") %>%
  arrange(desc(total))
pop_by_rabbit$Rabbit <- factor(pop_by_rabbit$Rabbit, levels = rabbit_order2$Rabbit)

pop_by_rabbit$Pop_3 <- factor(pop_by_rabbit$Pop_3,
  levels = c("Classical", "DA_Transient", "DA_Sustained", "Permanently_Dormant"))

pop_colors <- c(
  "Classical" = "#3498DB",
  "DA_Transient" = "#E74C3C",
  "DA_Sustained" = "#2ECC71",
  "Permanently_Dormant" = "#95A5A6"
)

# Stacked bar: counts
p_count <- ggplot(pop_by_rabbit, aes(x = Rabbit, y = n, fill = Pop_3)) +
  geom_col(width = 0.8) +
  scale_fill_manual(values = pop_colors) +
  labs(x = "Rabbit", y = "Number of Cells",
       title = "Cell Population Distribution Across Rabbits",
       subtitle = "Absolute cell counts by biological classification",
       fill = "Population") +
  theme_minimal(base_size = 12) +
  theme(
    plot.title = element_text(face = "bold"),
    axis.text.x = element_text(angle = 45, hjust = 1, size = 8),
    legend.position = "right"
  )

# Stacked bar: proportions
p_prop <- ggplot(pop_by_rabbit, aes(x = Rabbit, y = proportion, fill = Pop_3)) +
  geom_col(width = 0.8) +
  scale_fill_manual(values = pop_colors) +
  scale_y_continuous(labels = scales::percent_format()) +
  labs(x = "Rabbit", y = "Proportion of Cells",
       title = "Cell Population Proportions Across Rabbits",
       subtitle = "Relative composition by biological classification",
       fill = "Population") +
  theme_minimal(base_size = 12) +
  theme(
    plot.title = element_text(face = "bold"),
    axis.text.x = element_text(angle = 45, hjust = 1, size = 8),
    legend.position = "right"
  )

# Combine count + proportion
combined_dist <- grid.arrange(
  p_count, p_prop, ncol = 2,
  top = grid::textGrob(
    "Distribution of SAN Cell Populations Across Rabbits",
    gp = grid::gpar(fontsize = 15, fontface = "bold")
  )
)

ggsave(file.path(OUTPUT_DIR, "Population_distribution_by_rabbit.png"), combined_dist,
       width = 16, height = 7, dpi = 300)
cat("Saved: Population_distribution_by_rabbit.png\n")


# ============================================================
# FIGURE C: FlexMix Cluster Composition by Rabbit
# ============================================================
cat("Creating FlexMix cluster distribution by rabbit...\n")

cluster_by_rabbit <- cell_info %>%
  group_by(Rabbit, Label) %>%
  summarise(n = n(), .groups = "drop") %>%
  group_by(Rabbit) %>%
  mutate(proportion = n / sum(n)) %>%
  ungroup()

cluster_by_rabbit$Rabbit <- factor(cluster_by_rabbit$Rabbit, levels = levels(cell_info$Rabbit))

p_cluster_rabbit <- ggplot(cluster_by_rabbit, aes(x = Rabbit, y = proportion, fill = Label)) +
  geom_col(width = 0.8) +
  scale_fill_manual(values = c(
    setNames(c("#3498DB", "#E74C3C", "#2ECC71", "#F39C12", "#9B59B6",
               "#1ABC9C", "#E67E22", "#34495E"),
             paste0("Cl.", 1:8)),
    setNames("#9B59B6", paste0("Cl.", da_cluster, " (Reserve)"))
  )) +
  scale_y_continuous(labels = scales::percent_format()) +
  labs(x = "Rabbit", y = "Proportion of Cells",
       title = "FlexMix Cluster Composition by Rabbit",
       subtitle = "Unsupervised cluster assignments across animals",
       fill = "Cluster") +
  theme_minimal(base_size = 12) +
  theme(
    plot.title = element_text(face = "bold"),
    axis.text.x = element_text(angle = 45, hjust = 1, size = 8),
    legend.position = "right"
  )

ggsave(file.path(OUTPUT_DIR, "FlexMix_clusters_by_rabbit.png"), p_cluster_rabbit,
       width = 14, height = 6, dpi = 300)
cat("Saved: FlexMix_clusters_by_rabbit.png\n")

cat("\nDone. All additional plots saved.\n")
