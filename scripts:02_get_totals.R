library(tidyverse)
library(here)
library(httr2)

base_url <- "https://api.fda.gov/drug/event.json"

fda_get <- function(query) {
  request(base_url) |>
    req_url_query(!!!query) |>
    req_user_agent("Mozilla/5.0 (R student project)") |>
    req_perform() |>
    resp_body_json(simplifyVector = TRUE)
}

# total reports for one reaction term (NA if the request fails)
get_reaction_total <- function(term) {
  search <- paste0('patient.reaction.reactionmeddrapt.exact:"', term, '"')
  res <- tryCatch(fda_get(list(search = search, limit = 1)),
                  error = function(e) NULL)
  if (is.null(res)) return(NA_real_)
  res$meta$results$total
}

# 1. total reports in all of FAERS
N <- fda_get(list(limit = 1))$meta$results$total
N
write_csv(tibble(N = N), here("data", "raw", "faers_total.csv"))

# 2. keep the top 50 reactions per drug
reaction_counts <- read_csv(here("data", "raw", "reaction_counts.csv"))

top_reactions <- reaction_counts |>
  group_by(drug) |>
  slice_max(count, n = 50, with_ties = FALSE) |>
  ungroup()

write_csv(top_reactions, here("data", "raw", "top_reactions.csv"))
nrow(top_reactions)

# 3. look up the total for each unique reaction (takes a few minutes)
unique_terms <- unique(top_reactions$term)

reaction_totals <- tibble(
  term = unique_terms,
  reaction_total = map_dbl(unique_terms, function(t) {
    Sys.sleep(0.5)
    get_reaction_total(t)
  })
)

write_csv(reaction_totals, here("data", "raw", "reaction_totals.csv"))
sum(is.na(reaction_totals$reaction_total))
