# Load required packages for data manipulation, JSON parsing, file paths, and API requests
library(tidyverse)
library(jsonlite)
library(here)
library(httr2)

# Define the base endpoint for the openFDA Adverse Event Reporting System (FAERS) API
base_url <- "https://api.fda.gov/drug/event.json"

# Function to build, execute, and parson an API GET request into an R list
fda_get <- function(query) {
  request(base_url) |>
    req_url_query(!!!query) |>
    req_user_agent("Mozilla/5.0 (R student project)") |>
    req_perform() |>
    resp_body_json(simplifyVector = TRUE)
}

# Fetch the top adverse reaction counts for a given generic drug name
get_reaction_counts <- function(drug_name, limit = 500) {
  search <- paste0('patient.drug.openfda.generic_name:"', drug_name, '"')
  res <- tryCatch(
    fda_get(list(
      search = search,
      count = "patient.reaction.reactionmeddrapt.exact",
      limit = limit
    )),
    error = function(e) {
      message("Request failed for ", drug_name, ": ", conditionMessage(e))
      NULL
    }
  )
# Return NULL if request failed; otherwise extract 'results' and tag with drug name
  if (is.null(res)) return(NULL)
  as_tibble(res$results) |>
    mutate(drug = drug_name, .before = 1)
}

# Retrieve the total number of adverse event reports for a given drug
get_total_reports <- function(drug_name) {
  search <- paste0('patient.drug.openfda.generic_name:"', drug_name, '"')
  res <- fda_get(list(search = search, limit = 1))
  res$meta$results$total
}

drugs <- c("semaglutide", "liraglutide", "dulaglutide", "exenatide")

# Loop through each drug to collect reaction counts; 1-second cooldown
reaction_counts <- map_dfr(drugs, function(d) {
  Sys.sleep(1)
  get_reaction_counts(d)
})

drug_totals <- tibble(
  drug = drugs,
  total_reports = map_int(drugs, function(d) {
    Sys.sleep(1)
    get_total_reports(d)
  })
)

write_csv(reaction_counts, here("data", "raw", "reaction_counts.csv"))
write_csv(drug_totals, here("data", "raw", "drug_totals.csv"))
