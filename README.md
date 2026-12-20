# Disproportionality Analysis of GLP-1 Receptor Agonists in FAERS

An independent pharmacovigilance project in R. It uses the openFDA API (FDA Adverse Event Reporting System, FAERS) to find adverse reactions that are reported disproportionately often for **semaglutide, liraglutide, dulaglutide, and exenatide**, then checks the strongest signals against FDA drug labeling.

**Full report:** download [`reports/report.html`](reports/report.html) and open it in a browser.

> This is an educational project. Spontaneous reports cannot show that a drug caused a reaction, and nothing here is medical advice.

## Question

Which adverse reactions are reported disproportionately often for these four GLP-1 receptor agonists, and do the strongest signals match what is already listed on the product labels?

## Methods

1. **Data:** Pulled report counts from the openFDA drug event API by generic name (December 19, 2026). Analyzed the 50 most frequently reported reaction terms (MedDRA preferred terms) per drug, giving 200 drug-reaction pairs.
2. **Disproportionality analysis:** For each pair, built a 2x2 table of report counts and calculated the reporting odds ratio (ROR) with a 95% confidence interval.
   - ROR = (a/b) / (c/d)
   - 95% CI = exp( ln(ROR) ± 1.96 × sqrt(1/a + 1/b + 1/c + 1/d) )
3. **Signal criteria** (set before looking at results): lower 95% CI bound > 1 and at least 3 reports.
4. **Trend:** Counted reports received per year (2015-2025) for each drug, as a count and as a share of all FAERS reports that year.
5. **Validation:** Compared the 10 highest-ranked signals per drug (40 total) with one FDA label per drug on DailyMed, searching Warnings and Precautions and Adverse Reactions (clinical trial and postmarketing). Each signal was classified as *yes* (listed), *related* (closely connected effect listed or pharmacology described), or *no* (not listed), and by category (expected pharmacologic, indication-related, product use or lack of efficacy, other).

| Drug | Label used | Manufacturer | Version date |
|---|---|---|---|
| Dulaglutide | Trulicity (injection, solution) | Eli Lilly | November 17, 2026 |
| Exenatide | Byetta (injection) | AstraZeneca | September 2, 2025 |
| Liraglutide | Victoza (injection) | Novo Nordisk | October 14, 2025 |
| Semaglutide | Ozempic (injection, solution) | Novo Nordisk | June 1, 2026 |

Labels accessed December 2026.

## Key findings

- 161 of 200 drug-reaction pairs met the signal criteria. Because only the 50 most frequently reported reactions per drug were analyzed, most pairs were flagged.
- The two strongest signals were **early satiety for exenatide (ROR ≈ 198)** and **impaired gastric emptying for semaglutide (ROR ≈ 125)**, both consistent with the drugs' mechanism.
- Of the 40 top-ranked signals, **22 (55%)** were listed on the label or related to a labeled effect: 10 (25%) were listed by name and 12 (30%) were related. The other 18 (45%) were not listed.
- Most unlisted signals were diabetes-related markers (glucose, HbA1c) or dosing and administration terms, which reflect the disease and product handling rather than drug toxicity.
- A few unlisted signals, such as **pancreatic carcinoma for exenatide and liraglutide**, are hypotheses for further review, not findings.
- Semaglutide's share of FAERS reports rose from about 8 per 10,000 reports in 2018 to about 153 per 10,000 in 2025, while the other three drugs' shares declined or peaked and then fell.

![Top disproportionality signals by drug](output/forest_plot.png)

## Limitations

- FAERS reports are voluntary, can be duplicated, and do not establish causation.
- There is no denominator of exposed patients, so counts cannot be converted to incidence.
- Reports were pooled by generic name across products, routes, and indications, and each drug was validated against a single product label.
- Reporting is influenced by media attention, litigation, and prescribing trends.
- Many signals reflect confounding by indication (diabetes-related events).
- Overlapping MedDRA terms (for example, pancreatitis and acute pancreatitis) are counted separately.
- Only the top 50 reactions per drug were analyzed.
- Label classification was done by one reviewer and involves judgment.
- Reports were counted if the drug appeared in any role (suspect or concomitant), not only as the suspected cause.

## Repository structure

```
faers-glp-analysis/
├── scripts/            # numbered analysis scripts (run in order)
├── data/
│   ├── raw/            # openFDA counts pulled by scripts 01-02
│   └── clean/          # contingency table, RORs, signals, trends, validation
├── output/             # figures (PNG)
├── reports/            # report.qmd and rendered report.html
├── renv.lock           # package versions
└── README.md
```

## How to run

1. Open `faers-glp-analysis.Rproj` in RStudio and run `renv::restore()` to install the packages.
2. Run the scripts in order:

| Script | What it does |
|---|---|
| `01_pull_data.R` | Pulls reaction counts and drug totals from openFDA |
| `02_get_totals.R` | Gets total FAERS reports and per-reaction totals |
| `03_clean.R` | Builds the 2x2 table counts (a, b, c, d) |
| `04_analyze.R` | Calculates RORs and 95% confidence intervals |
| `05_signals.R` | Flags signals and lists the top 10 per drug |
| `06_trend.R` | Counts reports per year and makes trend plots |
| `07_validation.R` | Summarizes the label validation |
| `08_figures.R` | Makes the forest plot |

3. Render `reports/report.qmd` (requires [Quarto](https://quarto.org/)).

**Notes**
- Scripts 01, 02, and 06 call the openFDA API and take several minutes. The raw data are included in `data/raw/`, so you can start at script 03.
- FAERS is updated regularly, so re-pulling the data later may give slightly different numbers.
- The label validation (`data/clean/validation.csv`) was filled in by hand from the DailyMed labels listed above. Script 07 reads it and writes `validation_clean.csv`, which script 08 uses for the forest plot.

## Data sources

- openFDA drug adverse event API: https://open.fda.gov/apis/drug/event/
- DailyMed drug labels: https://dailymed.nlm.nih.gov/

## Tools

R, tidyverse, httr2, ggplot2, Quarto, renv, Git/GitHub.

## Author

Rachel Truong