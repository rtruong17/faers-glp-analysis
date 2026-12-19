library(tidyverse)
library(here)

results <- read_csv(here("data", "clean", "results.csv"))

results <- results |>
  mutate(signal = lower > 1 & a >= 3)

# number of signals per drug
signal_counts <- results |>
  count(drug, signal)
print(signal_counts)

# top 10 signals per drug, ranked by ROR
top_signals <- results |>
  filter(signal) |>
  group_by(drug) |>
  slice_max(ror, n = 10, with_ties = FALSE) |>
  ungroup() |>
  arrange(drug, desc(ror)) |>
  select(drug, term, a, ror, lower, upper)

print(top_signals, n = 40)

# where do common GI reactions rank?
results |>
  filter(str_detect(term, regex("nausea|vomiting|diarrhoea", ignore_case = TRUE))) |>
  select(drug, term, a, ror, lower, upper) |>
  print()

write_csv(results, here("data", "clean", "signals.csv"))
write_csv(top_signals, here("data", "clean", "top_signals.csv"))
message("Saved signals.csv and top_signals.csv")

