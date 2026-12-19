library(tidyverse)
library(here)

contingency <- read_csv(here("data", "clean", "contingency.csv"))

ror <- function(a, b, c, d) {
  est <- (a / b) / (c / d)
  se  <- sqrt(1/a + 1/b + 1/c + 1/d)
  tibble(
    ror   = est,
    lower = exp(log(est) - 1.96 * se),
    upper = exp(log(est) + 1.96 * se)
  )
}

# test on made-up numbers first
print(ror(10, 90, 100, 900))   # ROR should be exactly 1
print(ror(20, 80, 100, 900))   # ROR should be 2.25

results <- contingency |>
  bind_cols(ror(contingency$a, contingency$b, contingency$c, contingency$d))

write_csv(results, here("data", "clean", "results.csv"))

results |>
  arrange(desc(ror)) |>
  select(drug, term, a, ror, lower, upper) |>
  head(15) |>
  print()


