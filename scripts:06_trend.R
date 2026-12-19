library(tidyverse)
library(here)
library(httr2)

base_url <- "https://api.fda.gov/drug/event.json"

fda_get <- function(query) {
  request(base_url) |>
    req_url_query(!!!query) |>
    req_user_agent("Mozilla/5.0 (R student project)") |>
    req_timeout(30) |>
    req_perform() |>
    resp_body_json(simplifyVector = TRUE)
}

# reports received in one year (optionally for one drug)
# a 404 means "no matches", which is a real zero
get_year_total <- function(year, drug_name = NULL) {
  dates <- paste0("receivedate:[", year, "0101 TO ", year, "1231]")
  search <- if (is.null(drug_name)) {
    dates
  } else {
    paste0('patient.drug.openfda.generic_name:"', drug_name, '" AND ', dates)
  }
  Sys.sleep(0.5)
  tryCatch(
    fda_get(list(search = search, limit = 1))$meta$results$total,
    error = function(e) {
      if (grepl("404", conditionMessage(e))) 0 else NA_real_
    }
  )
}

drugs <- c("semaglutide", "liraglutide", "dulaglutide", "exenatide")
years <- 2015:2025   # 2026 is incomplete, so it is left out

# total FAERS reports per year (denominator)
year_totals <- tibble(
  year = years,
  all_reports = map_dbl(years, ~ get_year_total(.x))
)

# reports per drug per year
trend <- expand_grid(drug = drugs, year = years) |>
  mutate(reports = map2_dbl(year, drug, ~ get_year_total(.x, .y))) |>
  left_join(year_totals, by = "year") |>
  mutate(share_per_10000 = reports / all_reports * 10000)

print(trend, n = 50)
cat("Failed lookups:", sum(is.na(trend$reports)), "\n")

write_csv(trend, here("data", "clean", "trend.csv"))

dir.create(here("output"), showWarnings = FALSE)

p1 <- ggplot(trend, aes(year, reports, color = drug)) +
  geom_line(linewidth = 1) +
  geom_point() +
  scale_x_continuous(breaks = years) +
  labs(title = "FAERS reports per year, GLP-1 receptor agonists",
       x = "Year received", y = "Number of reports", color = "Drug") +
  theme_minimal()

p2 <- ggplot(trend, aes(year, share_per_10000, color = drug)) +
  geom_line(linewidth = 1) +
  geom_point() +
  scale_x_continuous(breaks = years) +
  labs(title = "Share of all FAERS reports mentioning each drug",
       x = "Year received", y = "Reports per 10,000 FAERS reports", color = "Drug") +
  theme_minimal()

ggsave(here("output", "trend_counts.png"), p1, width = 8, height = 5, dpi = 300)
ggsave(here("output", "trend_share.png"), p2, width = 8, height = 5, dpi = 300)

