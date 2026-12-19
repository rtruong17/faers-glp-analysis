library(tidyverse)
library(here)

validation <- read_csv(here("data", "clean", "validation_clean.csv"),
                       show_col_types = FALSE) |>
  mutate(on_label = factor(on_label, levels = c("yes", "related", "no")))

# order terms by ROR within each drug panel
plot_data <- validation |>
  mutate(label_id = fct_reorder(paste(term, drug, sep = "___"), ror))

p <- ggplot(plot_data, aes(x = ror, y = label_id, color = on_label)) +
  geom_vline(xintercept = 1, linetype = "dashed", color = "grey50") +
  geom_pointrange(aes(xmin = lower, xmax = upper), size = 0.4) +
  scale_x_log10() +
  scale_y_discrete(labels = function(x) str_remove(x, "___.*")) +
  scale_color_manual(
    values = c(yes = "#2a9d8f", related = "#e9c46a", no = "#e76f51"),
    name = "On label?"
  ) +
  facet_wrap(~ drug, scales = "free_y", ncol = 2) +
  labs(
    title = "Top disproportionality signals by drug",
    subtitle = "Reporting odds ratio with 95% CI (log scale); dashed line = no association",
    caption = "95% CIs are narrower than the points because of the large number of reports.",
    x = "Reporting odds ratio (log scale)", y = NULL
  ) +
  theme_minimal() +
  theme(legend.position = "bottom")

dir.create(here("output"), showWarnings = FALSE)
ggsave(here("output", "forest_plot.png"), p, width = 10, height = 8, dpi = 300)
message("Saved output/forest_plot.png")

