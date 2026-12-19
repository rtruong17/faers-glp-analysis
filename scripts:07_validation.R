library(tidyverse)
library(here)

path <- here("data", "clean", "validation.csv")
expected_cols <- c("drug", "term", "a", "ror", "lower", "upper",
                   "category", "on_label", "notes")

# ---- read the file, tolerating common export problems ----
lines <- readLines(path, warn = FALSE)
header_row <- which(str_detect(str_to_lower(lines), '^"?drug"?,'))[1]

if (is.na(header_row)) {
  # no header row found: assume the columns are in the expected order
  validation <- read_csv(path, col_names = expected_cols,
                         show_col_types = FALSE)
} else {
  # skip any title lines above the header
  validation <- read_csv(path, skip = header_row - 1,
                         show_col_types = FALSE)
}

# tidy column names: lowercase, underscores
names(validation) <- names(validation) |>
  str_to_lower() |>
  str_trim() |>
  str_replace_all("[ .]+", "_")

missing_cols <- setdiff(expected_cols, names(validation))
if (length(missing_cols) > 0) {
  stop("Missing columns: ", paste(missing_cols, collapse = ", "),
       "\nColumns found: ", paste(names(validation), collapse = ", "))
}

# standardize the text in the two classification columns
validation <- validation |>
  mutate(across(c(category, on_label), ~ str_to_lower(str_trim(.x))))

# ---- checks ----
cat("Rows:", nrow(validation), "(expected 40)\n")
print(colSums(is.na(validation[c("category", "on_label")])))
print(count(validation, on_label))
print(count(validation, category))

stopifnot(
  all(validation$on_label %in% c("yes", "related", "no")),
  all(validation$category %in% c("expected pharmacologic",
                                 "indication-related",
                                 "product use or lack of efficacy",
                                 "other"))
)

validation <- validation |>
  mutate(on_label = factor(on_label, levels = c("yes", "related", "no")))

# ---- overall ----
overall <- validation |>
  count(on_label) |>
  mutate(percent = round(100 * n / sum(n), 1))
print(overall)

# ---- by drug ----
by_drug <- validation |>
  count(drug, on_label) |>
  group_by(drug) |>
  mutate(percent = round(100 * n / sum(n), 1)) |>
  ungroup()
print(by_drug, n = 20)

# ---- by category ----
by_category <- validation |>
  count(category, on_label) |>
  group_by(category) |>
  mutate(percent = round(100 * n / sum(n), 1)) |>
  ungroup()
print(by_category, n = 30)

# ---- share on label ----
validation |>
  summarise(
    yes_only       = mean(on_label == "yes"),
    yes_or_related = mean(on_label %in% c("yes", "related"))
  ) |>
  print()

# ---- unlisted signals (hypotheses for discussion) ----
validation |>
  filter(on_label == "no") |>
  select(drug, term, category, notes) |>
  arrange(category, drug) |>
  print(n = 40)

# ---- figure ----
dir.create(here("output"), showWarnings = FALSE)

p <- ggplot(by_drug, aes(x = drug, y = n, fill = on_label)) +
  geom_col() +
  scale_fill_manual(
    values = c(yes = "#2a9d8f", related = "#e9c46a", no = "#e76f51"),
    name = "On label?"
  ) +
  labs(title = "Top 10 signals per drug: listed on product label?",
       x = NULL, y = "Number of signals") +
  theme_minimal()

ggsave(here("output", "validation_by_drug.png"), p,
       width = 7, height = 5, dpi = 300)

# ---- save tables ----
write_csv(overall,     here("data", "clean", "validation_summary_overall.csv"))
write_csv(by_drug,     here("data", "clean", "validation_summary_by_drug.csv"))
write_csv(by_category, here("data", "clean", "validation_summary_by_category.csv"))

message("Saved validation summaries and figure")

write_csv(validation, here("data", "clean", "validation_clean.csv"))

