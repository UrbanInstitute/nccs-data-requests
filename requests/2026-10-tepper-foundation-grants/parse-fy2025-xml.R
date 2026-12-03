# List the grants paid on one Form 990-PF return read directly from the IRS.
#
# Why this script exists: the IRS released The Tepper Foundation's return for
# the year ending 2025-11-30 on 2026-10-21. The e-file tables that
# build-grants.R reads were built before that date, so the return is not in
# them.
#
# Terms used in this file:
#   grants paid schedule  the itemized list of grants on the return
#   Part I line 25        the foundation's own total of grants paid
#   request folder        requests/2026-10-tepper-foundation-grants
#
# Before running, fetch the return (one XML file of about 180 KB). From the
# top folder of the repo:
#
#   mkdir -p requests/2026-10-tepper-foundation-grants/data/xml-dl
#   python3 requests/2026-10-tepper-foundation-grants/fetch-irs-xml-from-zip.py \
#     https://apps.irs.gov/pub/epostcard/990/xml/2026/2026_TEOS_XML_09A.zip \
#     202602439349100115_public.xml \
#     requests/2026-10-tepper-foundation-grants/data/xml-dl/tepper.xml
#
# Then run:
#
#   Rscript requests/2026-10-tepper-foundation-grants/parse-fy2025-xml.R
#
# Result: data/deliverable/tepper-foundation-grants-fy2025-irs-batch-09a.csv
# in the request folder, one row per grant (172 rows). The script stops with
# an error if the grants paid schedule does not add up to Part I line 25.

request_folder <- here::here("requests", "2026-10-tepper-foundation-grants")
return_xml_path <- file.path(request_folder, "data", "xml-dl", "tepper.xml")
deliverable_folder <- file.path(request_folder, "data", "deliverable")
grants_csv_path <- file.path(deliverable_folder, "tepper-foundation-grants-fy2025-irs-batch-09a.csv")

# The e-file tables label a return by the calendar year its period begins.
# This return's period begins in December 2024.
TAX_YEAR <- 2024L

# Words that mark a food organization in a recipient name. A provisional
# name match, used only for the printed summary.
FOOD_NAME_PATTERN <- paste(
  "FOOD|HARVEST|FEEDING|NOURISH|KITCHEN|LOAVES|FARM TRUST|MEALS|PANTRY",
  "HUNGER|SOUP|FULFILL|LUNCH BREAK|GROW[ -]A[ -]ROW",
  sep = "|"
)


#' Read one field from every grant on the grants paid schedule
#'
#' @param grant_nodes The XML nodes of the grants paid schedule, one per grant.
#' @param field_path The XPath of the field, relative to one grant node.
#' @return A character vector with one value per grant. A grant without the
#'   field gets `NA`.
#' @details `xml2::xml_find_first()` returns one result per grant node, so the
#'   values stay in the order of the schedule.
read_grant_field <- function(grant_nodes, field_path) {
  field_nodes <- xml2::xml_find_first(grant_nodes, field_path)

  return(xml2::xml_text(field_nodes))
}


#' Build the table of grants paid from a Form 990-PF return
#'
#' @param return_document The parsed return, with XML namespaces removed.
#' @return A tibble with one row per grant, largest grant first: `tax_year`,
#'   `recipient`, `city`, `state`, `zip`, `amount`, `purpose`.
#' @details A recipient is an organization or a person. The organization name
#'   is used when the return gives one, and the person name when it does not.
read_grants_paid <- function(return_document) {
  grant_nodes <- xml2::xml_find_all(return_document, "//GrantOrContributionPdDurYrGrp")

  organization_name <- read_grant_field(grant_nodes, ".//RecipientBusinessName/BusinessNameLine1Txt")
  person_name <- read_grant_field(grant_nodes, ".//RecipientPersonNm")

  grants_paid <- tibble::tibble(
    tax_year = TAX_YEAR,
    recipient = dplyr::coalesce(organization_name, person_name),
    city = read_grant_field(grant_nodes, ".//RecipientUSAddress/CityNm"),
    state = read_grant_field(grant_nodes, ".//RecipientUSAddress/StateAbbreviationCd"),
    zip = read_grant_field(grant_nodes, ".//RecipientUSAddress/ZIPCd"),
    amount = as.numeric(read_grant_field(grant_nodes, ".//Amt")),
    purpose = read_grant_field(grant_nodes, ".//GrantOrContributionPurposeTxt")
  )

  grants_paid <- dplyr::arrange(grants_paid, dplyr::desc(amount))

  return(grants_paid)
}


#' Summarize the grants paid for the written answer
#'
#' @param grants_paid The table from `read_grants_paid()`.
#' @return A one-row data frame: total dollars, New Jersey dollars and grant
#'   count, the New Jersey share in percent, and New Jersey food dollars and
#'   grant count.
#' @details Food organizations are found by `FOOD_NAME_PATTERN` on the
#'   recipient name in capitals.
summarize_grants_paid <- function(grants_paid) {
  is_new_jersey <- !is.na(grants_paid$state) & grants_paid$state == "NJ"
  is_food_name <- grepl(FOOD_NAME_PATTERN, toupper(grants_paid$recipient))
  is_new_jersey_food <- is_new_jersey & is_food_name

  total_dollars <- sum(grants_paid$amount)
  new_jersey_dollars <- sum(grants_paid$amount[is_new_jersey])

  grants_summary <- data.frame(
    total_dollars = total_dollars,
    new_jersey_dollars = new_jersey_dollars,
    new_jersey_grants = sum(is_new_jersey),
    new_jersey_percent = round(100 * new_jersey_dollars / total_dollars, 1),
    new_jersey_food_dollars = sum(grants_paid$amount[is_new_jersey_food]),
    new_jersey_food_grants = sum(is_new_jersey_food)
  )

  return(grants_summary)
}


# ---- Read the return ----

if (!file.exists(return_xml_path)) {
  stop("The return is not at ", return_xml_path, ". Fetch it first: see the top of this script.")
}

return_document <- xml2::read_xml(return_xml_path)
xml2::xml_ns_strip(return_document)

grants_paid <- read_grants_paid(return_document)

# ---- Check the grants paid schedule against Part I line 25 ----

part_one_line_25_node <- xml2::xml_find_first(return_document, "//ContriPaidRevAndExpnssAmt")
part_one_line_25 <- as.numeric(xml2::xml_text(part_one_line_25_node))
schedule_total <- sum(grants_paid$amount)

cat("grants:", nrow(grants_paid), " schedule total:", schedule_total, " Part I line 25:", part_one_line_25, "\n")
stopifnot(schedule_total == part_one_line_25)

# ---- Print the summary and write the grants ----

print(summarize_grants_paid(grants_paid))

dir.create(deliverable_folder, recursive = TRUE, showWarnings = FALSE)
utils::write.csv(grants_paid, grants_csv_path, row.names = FALSE)
cat("wrote", grants_csv_path, "\n")
