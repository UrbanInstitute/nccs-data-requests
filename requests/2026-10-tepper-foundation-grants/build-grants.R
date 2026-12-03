# Build the grants-paid list for one private foundation from the public
# 990-PF e-file tables, reconciled to Part I line 25, and write the
# deliverable CSV. Run from the repo root, once per foundation:
#   Rscript requests/2026-10-tepper-foundation-grants/build-grants.R 852618674 2020 2025 david-and-nicole-tepper
#   Rscript requests/2026-10-tepper-foundation-grants/build-grants.R 223500313 2011 2025 tepper-foundation
# Arguments: EIN (9 digits), first tax year, last tax year, output slug.
# Years with no e-filed return are skipped; years with a return must
# reconcile.

suppressPackageStartupMessages({
  library(DBI)
  library(duckdb)
  library(dplyr)
})
source(here::here("R", "request_read.R"))

request_dir <- here::here("requests", "2026-10-tepper-foundation-grants")
script_args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(script_args) == 4)
foundation_ein <- script_args[1]
tax_years <- as.integer(script_args[2]):as.integer(script_args[3])
output_slug <- script_args[4]
efile_base <- "https://nccs-efile.s3.us-east-1.amazonaws.com/public/efilepf_v3_1"


# --- read one EIN from each year's table ----------------------------------

connection <- DBI::dbConnect(duckdb::duckdb(shared_home = FALSE))
DBI::dbExecute(connection, "INSTALL httpfs; LOAD httpfs;")

# Scope every read at row level: EIN, the in-column tax year (never trust
# the file-name year alone), and the return type.
read_pf_table_for_ein <- function(table_name, tax_year) {
  table_url <- sprintf("%s/%s-%d.parquet", efile_base, table_name, tax_year)
  query <- sprintf(
    paste(
      "SELECT * FROM read_parquet('%s')",
      "WHERE ORG_EIN = '%s' AND TAX_YEAR = '%d' AND RETURN_TYPE = '990PF'"
    ),
    table_url, foundation_ein, tax_year
  )
  DBI::dbGetQuery(connection, query)
}

grants_raw <- purrr::map_dfr(
  tax_years,
  function(tax_year) read_pf_table_for_ein("PF-P15-T01-SUPPLEMENTARY-INFO-GRANT-PAID", tax_year)
)

part_one_raw <- purrr::map_dfr(
  tax_years,
  function(tax_year) read_pf_table_for_ein("PF-P01-T00-REVENUE-EXPENSE", tax_year)
)

DBI::dbDisconnect(connection)

record_pin(
  request_dir,
  dataset = "efilepf-v3_1-grants-paid",
  vintage = sprintf("efilepf_v3_1@%d-%d", min(tax_years), max(tax_years)),
  source = sprintf("%s/PF-P15-T01-SUPPLEMENTARY-INFO-GRANT-PAID-{year}.parquet", efile_base),
  n_rows = nrow(grants_raw),
  note = sprintf("EIN %s, 990-PF grants paid schedule", foundation_ein)
)

record_pin(
  request_dir,
  dataset = "efilepf-v3_1-part-i",
  vintage = sprintf("efilepf_v3_1@%d-%d", min(tax_years), max(tax_years)),
  source = sprintf("%s/PF-P01-T00-REVENUE-EXPENSE-{year}.parquet", efile_base),
  n_rows = nrow(part_one_raw),
  note = sprintf("EIN %s, 990-PF Part I, used to reconcile grants paid", foundation_ein)
)


# --- tidy the grants list -------------------------------------------------

grants <- grants_raw |>
  dplyr::transmute(
    tax_year = as.integer(TAX_YEAR),
    recipient = dplyr::coalesce(
      dplyr::na_if(PF_15_G_PAID_RECIP_NAME_ORG_L1, ""),
      PF_15_G_PAID_RECIP_NAME_PERS
    ),
    city = PF_15_G_PAID_RECIP_ADDR_CITY,
    state = PF_15_G_PAID_RECIP_ADDR_STATE,
    zip = PF_15_G_PAID_RECIP_ADDR_ZIP,
    amount = as.numeric(PF_15_G_PAID_AMT),
    purpose = PF_15_G_PAID_PURPOSE
  ) |>
  dplyr::arrange(tax_year, dplyr::desc(amount))


# --- reconcile to Part I line 25 ------------------------------------------

# Exactly one Part I filing per e-filed tax year, and the same set of years
# in both inputs, before any amounts are compared. Years with no e-filed
# return are reported and skipped.
part_one_filings_per_year <- part_one_raw |>
  dplyr::count(tax_year = as.integer(TAX_YEAR), name = "filings")
filed_years <- part_one_filings_per_year$tax_year
missing_years <- setdiff(tax_years, filed_years)
cat("tax years with no e-filed 990-PF:", paste(missing_years, collapse = ", "), "\n")
stopifnot(
  all(part_one_filings_per_year$filings == 1),
  setequal(unique(grants$tax_year), filed_years),
  dplyr::n_distinct(grants_raw$URL) == length(filed_years)
)

reconciliation <- grants |>
  dplyr::group_by(tax_year) |>
  dplyr::summarise(schedule_total = sum(amount), .groups = "drop") |>
  dplyr::inner_join(
    part_one_raw |>
      dplyr::transmute(
        tax_year = as.integer(TAX_YEAR),
        part_one_total = as.numeric(PF_01_EXP_CONTR_PAID_BOOKS)
      ),
    by = "tax_year"
  ) |>
  dplyr::mutate(difference = schedule_total - part_one_total)

print(reconciliation)
stopifnot(
  nrow(reconciliation) == length(filed_years),
  all(reconciliation$difference == 0)
)


# --- write the deliverable ------------------------------------------------

deliverable_dir <- file.path(request_dir, "data", "deliverable")
dir.create(deliverable_dir, recursive = TRUE, showWarnings = FALSE)
deliverable_path <- file.path(
  deliverable_dir,
  sprintf("%s-grants-%d-%d.csv", output_slug, min(filed_years), max(filed_years))
)
utils::write.csv(grants, deliverable_path, row.names = FALSE)
cat("wrote", nrow(grants), "grants totalling", sum(grants$amount), "to", deliverable_path, "\n")
