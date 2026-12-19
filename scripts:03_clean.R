library(tidyverse)
library(here)

top_reactions   <- read_csv(here("data", "raw", "top_reactions.csv"))
drug_totals     <- read_csv(here("data", "raw", "drug_totals.csv"))
reaction_totals <- read_csv(here("data", "raw", "reaction_totals.csv"))
N               <- read_csv(here("data", "raw", "faers_total.csv"))$N

# a = drug + reaction
# b = drug, no reaction
# c = reaction, other drugs
# d = neither
contingency <- top_reactions |>
  rename(a = count) |>
  left_join(drug_totals, by = "drug") |>
  left_join(reaction_totals, by = "term") |>
  filter(!is.na(reaction_total)) |>          # drop failed lookups
  mutate(
    b = total_reports - a,
    c = reaction_total - a,
    d = N - a - b - c,
    term = str_to_sentence(term)             # tidy labels AFTER joining
  )

# checks: the script stops here if any of them fail
stopifnot(
  all(contingency$a > 0, contingency$b > 0, contingency$c > 0, contingency$d > 0),
  all(contingency$a + contingency$b == contingency$total_reports),
  all(contingency$a + contingency$c == contingency$reaction_total),
  anyDuplicated(contingency[c("drug", "term")]) == 0
)

print(count(contingency, drug))
print(summary(contingency[c("a", "b", "c", "d")]))

# save
dir.create(here("data", "clean"), showWarnings = FALSE, recursive = TRUE)
write_csv(contingency, here("data", "clean", "contingency.csv"))
message("Saved data/clean/contingency.csv with ", nrow(contingency), " rows")


