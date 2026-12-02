# The charts and tables for the nonprofit profile of Davidson County (Metro
# Nashville). Every table and chart names its filing population (reviewer's
# design rule, see REVIEWS.md).
#
# Sections:
#   A. Coverage: registry count against returns actually observed for tax
#      year 2023 (full 990, 990-EZ, 990-PF, none seen). The CORE tier has no
#      990-N file, so postcard filers and non-filers are one group.
#   B. Starts: registry recognitions (ruling year) of organizations still on
#      the registry, by year.
#   C. Exits, two series kept separate: (1) stopped filing: no return of
#      either type for three years and none since (the rule is in
#      exit-rule.R); (2) left the registry: last registry vintage seen before
#      2026.
#   D. Operating expenses by percentile, tax year 2023, full 990 and 990-EZ
#      together, all Davidson charities and human services.
#   E. Reported government grants (line 1e) as a share of revenue, 2020 to
#      2023, full-990 charities, Davidson vs peer metros vs rest of US.
#   F. Full-990 charity filers, inflation-adjusted spending and reported
#      employees, 2019 to 2023, indexed to 2019.
#   G. Human services charities by type, and Davidson against the similar
#      metros: recognitions, median spending, housing and shelter.
#
# Tax year means the IRS form year (period beginning in that year). The
# CORE files label a return by period-end year and are relabeled here (see
# tax-year-rule.R and checklist.md).

library(dplyr)
library(ggplot2)

request_dir <- here::here("requests", "2026-10-nashville-msa")
source(here::here("R", "request_read.R"))
source(file.path(request_dir, "tax-year-rule.R"))
source(file.path(request_dir, "exit-rule.R"))
data_dir <- file.path(request_dir, "data")
output_dir <- file.path(request_dir, "output")

davidson_fips <- "47037"

# Hospitals and universities whose registry NTEE code is undefined, so the
# code-based flag used by the round 1 panel misses them. Applied to every
# population in this script, including the panel-based sections E and F.
hos_uni_supplement <- c("620485733",   # Lipscomb University
                        "061395640")   # Richmond, The American International University in London (Nashville office)

registry_tn <- arrow::read_parquet(file.path(data_dir, "universe_tn.parquet"))

davidson_registry <- registry_tn |>
  filter(geo_county_fips == davidson_fips) |>
  mutate(
    is_501c3 = as.integer(subsection_code) == 3L,
    is_private_foundation = is_501c3 & foundation_code %in% c("2", "3", "4"),
    is_charity = is_501c3 & !is_private_foundation,
    # Hospitals and universities are flagged by the NTEE-V2 subsector code.
    # Institutions whose registry NTEE code is undefined are not caught by
    # the code; the Davidson ones found by listing full-990 filers with
    # undefined codes and expenses over $20M are added here by EIN
    # (second-analyst review, 2026-10-29).
    is_hos_uni = nteev2_subsector %in% c("HOS", "UNI") | ein9 %in% hos_uni_supplement,
    is_human_services = nteev2_subsector %in% "HMS",
    ruling_year = as.integer(substr(as.character(ruling_date), 1, 4)),
    on_registry_2026 = last_year_in_bmf >= 2026
  )

save_chart <- function(plot, file_name, width = 8, height = 5) {
  ggsave(file.path(output_dir, file_name), plot, width = width, height = height, dpi = 150, bg = "white")
}


# --- CORE returns for Tennessee EINs, relabeled to form year ----------------

# The conversion is in tax-year-rule.R: the tax year stated on the e-filed
# return where the CORE return matches one, else worked out from the month
# the period ends (exact for 12-month years, approximate for short ones).
header_tax_years <- read_header_tax_years(request_dir, 2015:2023)

#' Date CORE returns by IRS form year
#'
#' @param core_table CORE rows with `ein` and `tax_period`.
#' @param header_tax_years Output of `read_header_tax_years()`, or NULL for
#'   990-PF rows.
#' @return `core_table` with `ein9`, `form_year` and the columns added by
#'   `add_irs_tax_year()`.
relabel_form_year <- function(core_table, header_tax_years = NULL) {
  core_table |>
    add_irs_tax_year(header_tax_years) |>
    dplyr::mutate(form_year = irs_tax_year)
}

tn_ein9 <- unique(registry_tn$ein9)

core_990_ez <- bind_rows(lapply(2015:2024, function(core_year) {
  read_core(request_dir, tier = "merged", tax_year = core_year, form = "990combined",
            columns = c("ein", "tax_year", "source_form", "tax_period", "total_expenses", "total_revenue"),
            note = "Davidson coverage, exits and expense percentiles; relabeled to form year")
})) |>
  relabel_form_year(header_tax_years) |>
  filter(ein9 %in% tn_ein9)

cat("== CORE 990 and 990-EZ returns for Tennessee: tax year from the e-file header against the inferred year ==\n")
print(core_990_ez |>
        dplyr::summarise(core_returns = dplyr::n(),
                         matched_to_header = sum(!is.na(header_tax_year)),
                         year_changed = sum(!is.na(header_tax_year) & header_tax_year != inferred_tax_year)) |>
        as.data.frame())

core_pf <- bind_rows(lapply(c(2015, 2016, 2020:2024), function(core_year) {
  read_core(request_dir, tier = "merged", tax_year = core_year, form = "990pf",
            columns = c("ein", "tax_year", "tax_period"),
            note = "Davidson coverage and exits (990-PF); 2017-2019 absent from the tier")
})) |>
  relabel_form_year() |>
  mutate(source_form = "990pf") |>
  filter(ein9 %in% tn_ein9)

# The merged tier has no 990-PF for 2017-2019 (nccsdata documentation); the
# exit series below therefore treats private foundations separately.

efile_panel <- arrow::read_parquet(file.path(data_dir, "panel_990_national.parquet")) |>
  filter(ein9 %in% tn_ein9) |>
  transmute(ein9, form_year = tax_year, source_form = "990", total_expenses = exp_total,
            total_revenue = rev_total, employees)

# One record per EIN and form year, full 990 preferred over EZ, e-file and
# CORE unioned (each release misses some of the other's filings). A CORE
# copy of a filing that the e-file panel already holds is dropped whatever
# year the period-month rule assigned it, because short accounting periods
# can put the same filing in different years under the two labels
# (second-analyst review, 2026-10-29).
efile_filing_keys <- efile_panel |>
  filter(!is.na(total_expenses), !is.na(total_revenue)) |>
  distinct(ein9, total_expenses, total_revenue)

core_990_ez_new <- core_990_ez |>
  anti_join(efile_filing_keys, by = c("ein9", "total_expenses", "total_revenue"))

returns <- bind_rows(
  core_990_ez_new |> select(ein9, form_year, source_form, total_expenses, total_revenue) |> mutate(from = "core"),
  core_pf |> select(ein9, form_year, source_form) |> mutate(from = "core"),
  efile_panel |> select(ein9, form_year, source_form, total_expenses, total_revenue) |> mutate(from = "efile")
) |>
  mutate(form_rank = match(source_form, c("990", "990pf", "990ez")),
         source_rank = match(from, c("efile", "core"))) |>
  arrange(ein9, form_year, form_rank, source_rank) |>
  distinct(ein9, form_year, .keep_all = TRUE)


# --- A. Coverage: registry against observed returns, tax year 2023 ---------

returns_2023 <- returns |> filter(form_year == 2023L) |> select(ein9, source_form_2023 = source_form)

coverage <- davidson_registry |>
  filter(on_registry_2026) |>
  left_join(returns_2023, by = "ein9") |>
  mutate(filing_2023 = case_when(
    source_form_2023 == "990" ~ "Full Form 990",
    source_form_2023 == "990ez" ~ "Form 990-EZ",
    source_form_2023 == "990pf" ~ "Form 990-PF",
    TRUE ~ "No return seen (990-N postcard or none)"
  ))

coverage_table <- bind_rows(
  coverage |> mutate(population = "All registered organizations"),
  coverage |> filter(is_501c3) |> mutate(population = "501(c)(3), all"),
  coverage |> filter(is_charity) |> mutate(population = "501(c)(3) public charities"),
  coverage |> filter(is_charity, !is_hos_uni) |> mutate(population = "501(c)(3) public charities excl. hospitals and universities"),
  coverage |> filter(is_charity, is_human_services) |> mutate(population = "501(c)(3) human services charities")
) |>
  count(population, filing_2023) |>
  group_by(population) |>
  mutate(registry_count = sum(n), share = round(100 * n / registry_count)) |>
  ungroup()

cat("== A. Davidson County registry (on the 2026 registry) against tax year 2023 returns observed ==\n")
print(coverage_table |> select(population, registry_count, filing_2023, n, share) |> as.data.frame())
write.csv(coverage_table, file.path(output_dir, "chart_a_coverage_ty2023.csv"), row.names = FALSE)

# "No return seen" also holds organizations recognized after the filing
# year being measured (second-analyst review, 2026-11-09). Recognition is
# not founding, so these are a timing group, not a non-filing group.
coverage_recognized_later <- dplyr::bind_rows(
  coverage |> dplyr::mutate(population = "All registered organizations"),
  coverage |> dplyr::filter(is_charity) |> dplyr::mutate(population = "501(c)(3) public charities"),
  coverage |> dplyr::filter(is_charity, !is_hos_uni) |> dplyr::mutate(population = "501(c)(3) public charities excl. hospitals and universities"),
  coverage |> dplyr::filter(is_charity, is_human_services) |> dplyr::mutate(population = "501(c)(3) human services charities")
) |>
  dplyr::filter(is.na(source_form_2023)) |>
  dplyr::group_by(population) |>
  dplyr::summarise(no_return_seen = dplyr::n(),
                   recognized_after_2023 = sum(ruling_year > 2023L, na.rm = TRUE),
                   ruling_year_missing = sum(is.na(ruling_year)),
                   .groups = "drop")

cat("\n== A1b. No 2023 return seen: how many were recognized after 2023 ==\n")
print(as.data.frame(coverage_recognized_later))
write.csv(coverage_recognized_later, file.path(output_dir, "chart_a1b_recognized_after_2023.csv"), row.names = FALSE)

cat("\n== A2. Hospitals and universities on the Davidson registry (NTEE-V2 subsector HOS or UNI) ==\n")
print(coverage |> filter(is_501c3, is_hos_uni) |> count(nteev2_subsector, filing_2023) |> as.data.frame())
hos_uni_expenses <- coverage |> filter(is_501c3, source_form_2023 == "990") |>
  inner_join(returns |> filter(form_year == 2023L) |> select(ein9, total_expenses), by = "ein9") |>
  group_by(is_hos_uni) |> summarise(filers = n(), expenses_bn = round(sum(total_expenses, na.rm = TRUE) / 1e9, 2), .groups = "drop")
print(as.data.frame(hos_uni_expenses))


# --- B. Starts: recognitions by ruling year, organizations still registered ---

starts <- davidson_registry |>
  filter(on_registry_2026, ruling_year >= 2005, ruling_year <= 2026) |>
  mutate(group = case_when(is_charity & is_human_services ~ "Human services charities",
                           is_charity ~ "Other public charities",
                           is_private_foundation ~ "Private foundations",
                           TRUE ~ "Other exempt organizations")) |>
  count(ruling_year, group)

cat("\n== B. Davidson recognitions by ruling year, organizations still on the 2026 registry (2026 partial) ==\n")
print(starts |> tidyr::pivot_wider(names_from = group, values_from = n, values_fill = 0) |> as.data.frame())
write.csv(starts, file.path(output_dir, "chart_b_starts_by_ruling_year.csv"), row.names = FALSE)

# Every chart follows the Urban Institute chart style (the urbnthemes
# package, https://github.com/UrbanInstitute/urbnthemes), applied chart by
# chart. The Urban font is Lato. Where Lato is not installed, the charts use
# the default sans font.
#
# One color keeps one meaning in every chart: cyan is the subject of the
# profile (Davidson, or human services charities), and gray is what it is
# compared with.
lato_is_installed <- "Lato" %in% systemfonts::system_fonts()$family
urban_font_family <- if (lato_is_installed) "Lato" else ""

urban_cyan <- "#1696d2"
urban_light_cyan <- "#a2d4ec"
urban_yellow <- "#fdbf11"
urban_black <- "#000000"
urban_gray <- "#d2d2d2"
urban_dark_gray <- "#848081"
urban_grid_gray <- "#dedddd"

#' Urban Institute chart theme, sized for a Word page
#'
#' @return A ggplot2 theme object to add to a chart.
#' @details The Urban print theme with black axis and legend text at a size
#'   that stays readable when the chart is placed in a Word document.
urban_chart_theme <- function() {
  chart_theme <- urbnthemes::theme_urbn_print(base_size = 12, base_family = urban_font_family) +
    ggplot2::theme(
      axis.text = ggplot2::element_text(colour = "black", size = 12),
      legend.text = ggplot2::element_text(colour = "black", size = 11),
      strip.text = ggplot2::element_text(colour = "black", size = 12, face = "bold", hjust = 0)
    )

  return(chart_theme)
}

# Human services charities take the lead color and sit at the bottom of each
# bar, where their height can be read straight off the axis.
recognition_group_colors <- c(
  "Human services charities" = urban_cyan,
  "Other public charities" = urban_gray,
  "Private foundations" = urban_black,
  "Other exempt organizations" = urban_yellow
)

# The chart covers 2014 to 2025, the years the profile text and its table
# discuss. ggplot stacks the first factor level on top, so the order is
# reversed here and the legend is reversed back.
recognitions_to_plot <- starts |>
  dplyr::filter(ruling_year >= 2014, ruling_year <= 2025) |>
  dplyr::mutate(group = factor(group, levels = rev(names(recognition_group_colors))))

# The total for each year, written above its bar.
recognition_totals <- recognitions_to_plot |>
  dplyr::group_by(ruling_year) |>
  dplyr::summarise(organizations = sum(n), .groups = "drop")

chart_b <- ggplot2::ggplot(recognitions_to_plot, ggplot2::aes(ruling_year, n)) +
  ggplot2::geom_col(ggplot2::aes(fill = group), width = 0.8) +
  ggplot2::geom_text(
    data = recognition_totals,
    ggplot2::aes(y = organizations, label = organizations),
    vjust = -0.5, size = 4, family = urban_font_family
  ) +
  ggplot2::scale_fill_manual(values = recognition_group_colors, guide = ggplot2::guide_legend(reverse = TRUE)) +
  ggplot2::scale_x_continuous(breaks = 2014:2025) +
  ggplot2::scale_y_continuous(limits = c(0, 400), breaks = seq(0, 400, by = 100), expand = c(0, 0)) +
  ggplot2::labs(
    title = "IRS recognitions in Davidson County more than doubled\nfrom 2021 to 2025",
    subtitle = "Organizations still in the BMF in 2026, by the year the IRS recognized them",
    x = NULL, y = NULL, fill = NULL
  ) +
  urban_chart_theme()
save_chart(chart_b, "chart_b_starts.png")


# --- C. Exits: two series, kept separate ----------------------------------

# (1) Stopped filing. Universe: Davidson organizations (not private
# foundations, because 990-PF is absent from the tier for 2017-2019) that
# filed any 990 or 990-EZ for form years 2015 to 2021. An organization stops
# filing after form year Y if it filed for Y and nothing for Y+1 and Y+2.
filers_990_ez <- returns |>
  filter(source_form %in% c("990", "990ez")) |>
  semi_join(davidson_registry |> filter(!is_private_foundation), by = "ein9")

filed_years <- filers_990_ez |> distinct(ein9, form_year)

stopped <- bind_rows(lapply(2015:2022, function(last_year) {
  filed_last <- filed_years |> filter(form_year == last_year) |> pull(ein9)
  filed_after <- filed_years |> filter(form_year %in% c(last_year + 1L, last_year + 2L)) |> pull(ein9)
  tibble(last_form_year = last_year, filers = length(filed_last),
         stopped_after = sum(!(filed_last %in% filed_after)))
})) |>
  mutate(exit_year = last_form_year + 1L, share_pct = round(100 * stopped_after / filers, 1),
         status = if_else(last_form_year >= 2022L, "provisional: 2024 release partial", "judged"))

cat("\n== C1. Stopped filing: Davidson 990/990-EZ filers (not private foundations) with no return in the next two form years ==\n")
print(as.data.frame(stopped))
write.csv(stopped, file.path(output_dir, "chart_c1_stopped_filing.csv"), row.names = FALSE)

# (1b) How often a filing gap ends. The reviewer's point (2026-11-09): gaps
# of several years followed by a new return are common, so a two-year gap
# overstates exits. Measured here on the same filers: for each last form
# year, the share with no return for the next 2, 3, 4 and 5 form years, and
# of those with a two-year gap, the share that filed again by form year
# 2023. Form year 2024 is left out because that release is partial.

last_complete_form_year <- 2023L

gap_grid <- tidyr::expand_grid(last_year = 2015:2021, gap_years = 2:5) |>
  dplyr::filter(last_year + gap_years <= last_complete_form_year)

filing_gaps <- purrr::map2(gap_grid$last_year, gap_grid$gap_years, count_filing_gap,
                           filed_years = filed_years, final_year = last_complete_form_year) |>
  dplyr::bind_rows() |>
  dplyr::mutate(gap_share_pct = round(100 * with_gap / filers, 1),
                filed_again_pct = round(100 * filed_again / with_gap))

cat("\n== C1b. Filing gaps of 2 to 5 years, and how many file again by form year 2023 ==\n")
print(as.data.frame(filing_gaps))
write.csv(filing_gaps, file.path(output_dir, "chart_c1b_filing_gaps.csv"), row.names = FALSE)

# (1c) The main exit series, on the rule in Harrison and Oxley (2025,
# Nonprofit Management and Leadership 36:57-69): an organization exits
# after its last return if it files nothing for the next three form years
# and does not file again in the data. The last three form years of the
# data (2021 to 2023) carry no rate. For last returns for 2020 the three
# years are observed but no later year is, so that rate can only fall.
exits_three_year <- filing_gaps |>
  dplyr::filter(gap_years == 3L) |>
  dplyr::mutate(
    later_year_observed = years_observed_after_gap > 0L,
    exits = with_gap - dplyr::coalesce(filed_again, 0L),
    exit_share_pct = round(100 * exits / filers, 1),
    first_year_without_return = last_form_year + 1L,
    status = dplyr::if_else(later_year_observed,
                            "No return for three years or since",
                            "No return for three years; no later year to check yet")
  ) |>
  dplyr::select(last_form_year, first_year_without_return, filers, exits, exit_share_pct, status)

cat("\n== C1c. Exits: no return for three years and none since (main series) ==\n")
print(as.data.frame(exits_three_year))
write.csv(exits_three_year, file.path(output_dir, "chart_c1c_exits_three_year.csv"), row.names = FALSE)

# The 2021 bar is lighter because it can still fall: three years without a
# return have passed, but there is no later year in which to see a return.
stopped_filing_colors <- c(
  "Later years also checked" = urban_cyan,
  "May fall as later returns arrive" = urban_light_cyan
)

stopped_filing_to_plot <- exits_three_year |>
  dplyr::mutate(
    bar_status = dplyr::if_else(status == "No return for three years or since",
                                "Later years also checked", "May fall as later returns arrive"),
    bar_label = paste0(format(exit_share_pct, nsmall = 1), "%")
  )

chart_c <- ggplot2::ggplot(stopped_filing_to_plot, ggplot2::aes(first_year_without_return, exit_share_pct)) +
  ggplot2::geom_col(ggplot2::aes(fill = bar_status), width = 0.7) +
  ggplot2::geom_text(ggplot2::aes(label = bar_label), vjust = -0.5, size = 4, family = urban_font_family) +
  ggplot2::scale_x_continuous(breaks = 2016:2021) +
  ggplot2::scale_y_continuous(limits = c(0, 6.5), breaks = seq(0, 6, by = 2), expand = c(0, 0),
                              labels = function(share) paste0(share, "%")) +
  ggplot2::scale_fill_manual(values = stopped_filing_colors) +
  ggplot2::labs(
    title = "Between 3 and 6 percent of Davidson filers stopped filing each year",
    subtitle = "Share of 990 and 990-EZ filers with no return for three years and none since,\nby the first year without a return. Returns through tax year 2023.",
    x = NULL, y = NULL, fill = NULL
  ) +
  urban_chart_theme()
save_chart(chart_c, "chart_c_stopped_filing.png")

# (2) Left the registry. For each year, every Davidson organization on the
# registry the year before, and the share of them absent from that year on
# (last registry year seen is the year before). All organizations, new ones
# entering as they are recognized. Registry vintages step and revocation
# lists lag, so the series is lumpy (round 1 caveat 6).
left_registry <- bind_rows(lapply(2015:2026, function(year) {
  on_registry_prior <- davidson_registry |>
    filter(first_year_in_bmf <= year - 1L, last_year_in_bmf >= year - 1L)
  tibble(
    left_year = year,
    on_registry_prior_year = nrow(on_registry_prior),
    left = sum(on_registry_prior$last_year_in_bmf == year - 1L),
    charities_on_registry_prior_year = sum(on_registry_prior$is_charity),
    charities_left = sum(on_registry_prior$is_charity & on_registry_prior$last_year_in_bmf == year - 1L)
  )
})) |>
  mutate(share_pct = round(100 * left / on_registry_prior_year, 1),
         charities_share_pct = round(100 * charities_left / charities_on_registry_prior_year, 1))

cat("\n== C2. Left the registry: Davidson organizations on the registry the year before, share absent from that year on ==\n")
print(as.data.frame(left_registry))
write.csv(left_registry, file.path(output_dir, "chart_c2_left_registry.csv"), row.names = FALSE)

# --- D. Operating expenses by percentile, tax year 2023 --------------------

expenses_2023 <- returns |>
  filter(form_year == 2023L, source_form %in% c("990", "990ez"), !is.na(total_expenses), total_expenses > 0) |>
  inner_join(davidson_registry |> filter(is_charity) |> select(ein9, is_hos_uni, is_human_services), by = "ein9")

# Why the expense table counts differ from the coverage table: this table
# takes every 2023 filer whether or not it is still in the 2026 BMF, and
# drops filers reporting zero or no expenses (second-analyst review).
expense_population_bridge <- returns |>
  dplyr::filter(form_year == 2023L, source_form %in% c("990", "990ez")) |>
  dplyr::inner_join(davidson_registry |> dplyr::filter(is_charity, !is_hos_uni) |>
                      dplyr::select(ein9, on_registry_2026), by = "ein9") |>
  dplyr::group_by(source_form) |>
  dplyr::summarise(filers_2023 = dplyr::n(),
                   still_in_2026_bmf = sum(on_registry_2026),
                   no_longer_in_bmf = sum(!on_registry_2026),
                   zero_or_missing_expenses = sum(is.na(total_expenses) | total_expenses <= 0),
                   in_expense_table = sum(!is.na(total_expenses) & total_expenses > 0),
                   .groups = "drop")
cat("\n== D0. From the coverage table to the expense table, Davidson charities excl. hospitals and universities ==\n")
print(as.data.frame(expense_population_bridge))

percentile_table <- function(values, label) {
  qs <- quantile(values, c(0.1, 0.25, 0.5, 0.75, 0.9, 0.95), na.rm = TRUE)
  tibble(population = label, filers = length(values),
         p10 = qs[1], p25 = qs[2], median = qs[3], p75 = qs[4], p90 = qs[5], p95 = qs[6],
         share_under_250k = round(100 * mean(values < 250e3)),
         share_under_1m = round(100 * mean(values < 1e6)))
}

percentiles <- bind_rows(
  percentile_table(expenses_2023$total_expenses, "All Davidson charities, full 990 and 990-EZ"),
  percentile_table(expenses_2023$total_expenses[!expenses_2023$is_hos_uni], "Excl. hospitals and universities"),
  percentile_table(expenses_2023$total_expenses[expenses_2023$is_human_services], "Human services"),
  percentile_table(expenses_2023 |> filter(source_form == "990", !is_hos_uni) |> pull(total_expenses), "Full 990 only, excl. hospitals and universities"),
  percentile_table(expenses_2023 |> filter(source_form == "990", is_human_services) |> pull(total_expenses), "Full 990 only, human services")
)

cat("\n== D. Total expenses by percentile, tax year 2023, Davidson 501(c)(3) public charities ==\n")
print(percentiles |> mutate(across(p10:p95, ~ round(.x / 1e3))) |> as.data.frame())
cat("(p10 to p95 in $ thousands; filers reporting zero expenses dropped; 990-N filers, under $50,000 in receipts, are not in any row)\n")
write.csv(percentiles, file.path(output_dir, "chart_d_expense_percentiles_ty2023.csv"), row.names = FALSE)

# How much of the money the 990-EZ filers account for (reviewer, 2026-11-09).
ez_weight <- expenses_2023 |>
  dplyr::filter(!is_hos_uni) |>
  dplyr::group_by(source_form) |>
  dplyr::summarise(filers = dplyr::n(),
                   median_expenses = stats::median(total_expenses, na.rm = TRUE),
                   sum_expenses = sum(total_expenses, na.rm = TRUE),
                   sum_revenue = sum(total_revenue, na.rm = TRUE),
                   .groups = "drop") |>
  dplyr::mutate(share_of_filers_pct = round(100 * filers / sum(filers), 1),
                share_of_expenses_pct = round(100 * sum_expenses / sum(sum_expenses), 1),
                share_of_revenue_pct = round(100 * sum_revenue / sum(sum_revenue), 1))

cat("\n== D2. Full 990 against 990-EZ filers, tax year 2023, Davidson charities excl. hospitals and universities ==\n")
print(as.data.frame(ez_weight))
write.csv(ez_weight, file.path(output_dir, "chart_d2_ez_weight_ty2023.csv"), row.names = FALSE)

chart_d_data <- expenses_2023 |>
  filter(!is_hos_uni) |>
  mutate(population = if_else(is_human_services, "Human services", "All other charities"))
chart_d <- ggplot(chart_d_data, aes(total_expenses, colour = population)) +
  stat_ecdf(linewidth = 0.9) +
  scale_x_log10(breaks = c(1e4, 1e5, 1e6, 1e7, 1e8), labels = c("$10k", "$100k", "$1M", "$10M", "$100M")) +
  scale_y_continuous(labels = scales::percent) +
  labs(title = "Davidson County charities: total expenses, tax year 2023",
       subtitle = "Full 990 and 990-EZ filers, excl. hospitals and universities. Share of filers at or below each level.",
       x = "Total expenses (log scale)", y = "Share of filers", colour = NULL) +
  theme_minimal(base_size = 11) + theme(legend.position = "bottom")
save_chart(chart_d, "chart_d_expense_distribution.png")

# Box plot of the same spending table (requester, 2026-11-23). It is drawn
# from the percentile table, so it shows exactly the numbers in the profile:
# the box runs from the 25th to the 75th percentile, the line inside is the
# median, and the whiskers run from the 10th to the 90th percentile.
box_plot_labels <- c(
  "Excl. hospitals and universities" = "All charities, either form",
  "Human services" = "Human services, either form",
  "Full 990 only, excl. hospitals and universities" = "All charities, full 990 only",
  "Full 990 only, human services" = "Human services, full 990 only"
)

box_plot_data <- percentiles |>
  dplyr::filter(population %in% names(box_plot_labels)) |>
  dplyr::mutate(
    row_label = paste0(box_plot_labels[population], "\n(", trimws(format(filers, big.mark = ",")), " filers)"),
    # Rows are drawn bottom to top, so the factor order is reversed.
    row_label = factor(row_label, levels = rev(row_label)),
    median_label = paste0("Median $", format(round(median / 1e3), big.mark = ","), ",000")
  )

chart_d3 <- ggplot2::ggplot(box_plot_data, ggplot2::aes(y = row_label)) +
  ggplot2::geom_boxplot(
    ggplot2::aes(xmin = p10, xlower = p25, xmiddle = median, xupper = p75, xmax = p90),
    stat = "identity", width = 0.45, fill = urban_cyan, colour = "black"
  ) +
  ggplot2::geom_text(ggplot2::aes(x = median, label = median_label), vjust = -2.3, size = 4, family = urban_font_family) +
  ggplot2::scale_x_log10(breaks = c(3e4, 1e5, 1e6, 1e7), limits = c(2.5e4, 1.6e7),
                         labels = c("$30,000", "$100,000", "$1 million", "$10 million")) +
  ggplot2::labs(
    title = "Davidson County charities: total spending, tax year 2023",
    subtitle = "Public charities excl. hospitals and universities",
    x = "Total spending in 2023", y = NULL
  ) +
  urban_chart_theme() +
  ggplot2::theme(
    # The boxes run left to right, so the guide lines are vertical. The
    # Urban style draws horizontal ones by default.
    panel.grid.major.x = ggplot2::element_line(colour = urban_grid_gray),
    panel.grid.major.y = ggplot2::element_blank(),
    axis.line.x = ggplot2::element_blank(),
    axis.ticks = ggplot2::element_blank(),
    axis.title.x = ggplot2::element_text(colour = "black", size = 12)
  )
save_chart(chart_d3, "chart_d3_expense_boxplot.png", width = 8, height = 4.5)


# --- E. Reported government grants (line 1e) share of revenue, 2020-2023 ---

government_grants <- arrow::read_parquet(file.path(data_dir, "government_grants.parquet")) |>
  filter(form_type == "990", tax_year %in% 2020:2023) |>
  arrange(desc(filing_receipt_id)) |>
  distinct(ein, tax_year, .keep_all = TRUE) |>
  transmute(ein9 = ein, tax_year, govt_grants = coalesce(government_grants, 0))

panel_charities <- arrow::read_parquet(file.path(data_dir, "panel_charities.parquet")) |>
  filter(!(ein9 %in% hos_uni_supplement))

grant_share <- panel_charities |>
  filter(tax_year %in% 2020:2023) |>
  inner_join(government_grants, by = c("ein9", "tax_year")) |>
  mutate(group = case_when(grp == "Nashville" & geo_county_fips == davidson_fips ~ "Davidson County",
                           grp == "Peer metros" ~ "Peer metros",
                           grp == "Rest of US" ~ "Rest of US",
                           TRUE ~ NA_character_)) |>
  filter(!is.na(group)) |>
  mutate(human_services = focus == "HMS")

grant_share_table <- bind_rows(
  grant_share |> mutate(population = "All charities"),
  grant_share |> filter(human_services) |> mutate(population = "Human services")
) |>
  group_by(population, group, tax_year) |>
  summarise(filers = n(), share_reporting_1e = round(100 * mean(govt_grants > 0)),
            filers_reporting_1e = sum(govt_grants > 0),
            median_1e_share_of_revenue_pct = round(100 * stats::median((govt_grants / rev_total)[rev_total > 0], na.rm = TRUE), 3),
            aggregate_1e_share_of_revenue = round(100 * sum(govt_grants) / sum(rev_total, na.rm = TRUE), 1),
            .groups = "drop")

cat("\n== E. Line 1e government grants as a share of total revenue, full-990 charities excl. hospitals and universities ==\n")
print(as.data.frame(grant_share_table))
write.csv(grant_share_table, file.path(output_dir, "chart_e_govt_grant_share_2020_2023.csv"), row.names = FALSE)

# Davidson is the lead color. The two comparison groups are gray and are
# told apart by line type and by the name written at the end of each line.
place_labels <- c(
  "Davidson County" = "Davidson",
  "Peer metros" = "Similar metros",
  "Rest of US" = "Rest of the country"
)
place_colors <- c("Davidson" = urban_cyan, "Similar metros" = urban_black, "Rest of the country" = urban_dark_gray)
place_line_types <- c("Davidson" = "solid", "Similar metros" = "solid", "Rest of the country" = "dashed")
place_line_widths <- c("Davidson" = 1.6, "Similar metros" = 0.8, "Rest of the country" = 0.8)

grant_share_to_plot <- grant_share_table |>
  dplyr::mutate(
    place = factor(place_labels[group], levels = names(place_colors)),
    population = factor(population, levels = c("Human services", "All charities"),
                        labels = c("Human services charities", "All charities"))
  )

# The name and the 2023 figure, written at the right end of each line.
grant_share_end_labels <- grant_share_to_plot |>
  dplyr::filter(tax_year == 2023) |>
  dplyr::mutate(end_label = paste0(place, " ", format(aggregate_1e_share_of_revenue, nsmall = 1), "%"))

chart_e <- ggplot2::ggplot(grant_share_to_plot,
                           ggplot2::aes(tax_year, aggregate_1e_share_of_revenue, colour = place)) +
  ggplot2::geom_line(ggplot2::aes(linetype = place, linewidth = place)) +
  ggplot2::geom_point(size = 2) +
  ggrepel::geom_text_repel(
    data = grant_share_end_labels,
    ggplot2::aes(label = end_label),
    direction = "y", hjust = 0, nudge_x = 0.12, segment.colour = NA,
    size = 4, family = urban_font_family, xlim = c(2023.1, NA)
  ) +
  ggplot2::facet_wrap(~ population) +
  ggplot2::scale_colour_manual(values = place_colors) +
  ggplot2::scale_linetype_manual(values = place_line_types) +
  ggplot2::scale_linewidth_manual(values = place_line_widths) +
  ggplot2::scale_x_continuous(breaks = 2020:2023, limits = c(2020, 2025.4)) +
  ggplot2::scale_y_continuous(limits = c(0, 30), breaks = seq(0, 30, by = 10), expand = c(0, 0),
                              labels = function(share) paste0(share, "%")) +
  ggplot2::labs(
    title = "Davidson human services charities get less of their revenue from\ngovernment grants than those elsewhere",
    subtitle = "Government grants as a share of total revenue, charities filing the full Form 990",
    x = NULL, y = NULL
  ) +
  urban_chart_theme() +
  ggplot2::theme(legend.position = "none", panel.spacing.x = grid::unit(1.5, "lines"))
save_chart(chart_e, "chart_e_govt_grant_share.png", width = 10, height = 5)


# --- F. Filers, real spending, employees, 2019-2023, indexed ---------------

workforce <- panel_charities |>
  filter(tax_year %in% 2019:2023, grp == "Nashville", geo_county_fips == davidson_fips) |>
  group_by(tax_year) |>
  summarise(filers = n(), spending_2023_dollars = sum(exp_total * deflator, na.rm = TRUE),
            employees = sum(employees, na.rm = TRUE), .groups = "drop") |>
  mutate(across(c(filers, spending_2023_dollars, employees), ~ round(100 * .x / .x[tax_year == 2019], 1), .names = "{.col}_index"))

cat("\n== F. Davidson full-990 charities excl. hospitals and universities, 2019-2023 (index 2019 = 100) ==\n")
print(as.data.frame(workforce))

# Sensitivity: the same organizations in both 2019 and 2023 (balanced), and
# the 2019 to 2022 endpoint, because the 2023 e-file release is incomplete
# and the filer population changes.
davidson_panel <- panel_charities |> filter(grp == "Nashville", geo_county_fips == davidson_fips)
balanced_change <- function(end_year) {
  in_both <- davidson_panel |> filter(tax_year %in% c(2019, end_year)) |> count(ein9) |> filter(n == 2) |> pull(ein9)
  davidson_panel |> filter(ein9 %in% in_both, tax_year %in% c(2019, end_year)) |>
    group_by(tax_year) |> summarise(organizations = n(), employees = sum(employees, na.rm = TRUE),
                                    spending_2023_dollars = sum(exp_total * deflator, na.rm = TRUE), .groups = "drop") |>
    mutate(endpoint = end_year)
}
workforce_sensitivity <- bind_rows(balanced_change(2023), balanced_change(2022)) |>
  group_by(endpoint) |>
  summarise(organizations = first(organizations),
            employees_change_pct = round(100 * (last(employees) / first(employees) - 1), 1),
            spending_change_pct = round(100 * (last(spending_2023_dollars) / first(spending_2023_dollars) - 1), 1), .groups = "drop")
cat("\n== F2. Same organizations in both years (balanced): change from 2019 ==\n")
print(as.data.frame(workforce_sensitivity))
write.csv(workforce_sensitivity, file.path(output_dir, "chart_f_balanced_sensitivity.csv"), row.names = FALSE)
write.csv(workforce, file.path(output_dir, "chart_f_filers_spending_employees.csv"), row.names = FALSE)

# Three measures of the same organizations, each set to 100 in 2019. The
# name and the change to 2023 are written at the right end of each line.
measure_colors <- c("Organizations filing" = urban_dark_gray, "Spending" = urban_cyan, "Reported employees" = urban_black)

workforce_to_plot <- workforce |>
  dplyr::select(tax_year,
                `Organizations filing` = filers_index,
                Spending = spending_2023_dollars_index,
                `Reported employees` = employees_index) |>
  tidyr::pivot_longer(-tax_year, names_to = "measure", values_to = "index_value") |>
  dplyr::mutate(measure = factor(measure, levels = names(measure_colors)))

workforce_end_labels <- workforce_to_plot |>
  dplyr::filter(tax_year == 2023) |>
  dplyr::mutate(
    change_pct = round(index_value - 100),
    end_label = paste0(measure, " ", dplyr::if_else(change_pct > 0, "+", ""), change_pct, "%")
  )

chart_f <- ggplot2::ggplot(workforce_to_plot, ggplot2::aes(tax_year, index_value, colour = measure)) +
  ggplot2::geom_hline(yintercept = 100, colour = urban_black, linewidth = 0.4) +
  ggplot2::geom_line(linewidth = 1.2) +
  ggplot2::geom_point(size = 2) +
  ggplot2::geom_text(
    data = workforce_end_labels,
    ggplot2::aes(label = end_label),
    hjust = 0, nudge_x = 0.1, size = 4, family = urban_font_family
  ) +
  ggplot2::scale_colour_manual(values = measure_colors) +
  ggplot2::scale_x_continuous(breaks = 2019:2023, limits = c(2019, 2024.6)) +
  ggplot2::scale_y_continuous(limits = c(80, 125), breaks = seq(80, 120, by = 10)) +
  ggplot2::labs(
    # The title leaves employees out on purpose. The fall shown here is for
    # all filers and is mostly a change in which organizations filed; among
    # the same organizations in both years, employees were flat.
    title = "From 2019 to 2023, more Davidson charities filed and spending rose",
    subtitle = "2019 = 100. All charities filing the full Form 990 in each year.\nSpending is adjusted for inflation.",
    x = NULL, y = NULL
  ) +
  urban_chart_theme() +
  ggplot2::theme(legend.position = "none")
save_chart(chart_f, "chart_f_filers_spending_employees.png")

# --- G. Human services by type, and Davidson against similar metros --------

# These tables back the comparisons added to the profile on 2026-12-02 at
# the requester's ask. "Similar metros" are the 19 comparison metros (the
# rows of universe_peers.parquet outside the Nashville metro), counted as
# one pool of organizations, not as an average of 19 metro figures.

# The eight types of human services charity, by the first letter of the
# NTEE code.
human_services_type_names <- c(
  P = "General human services",
  N = "Recreation and sports",
  O = "Youth development",
  L = "Housing and shelter",
  I = "Crime and legal services",
  K = "Food and nutrition",
  J = "Employment",
  M = "Public safety and disaster relief"
)

registry_similar_metros <- arrow::read_parquet(file.path(data_dir, "universe_peers.parquet")) |>
  dplyr::filter(metro != "Nashville") |>
  dplyr::mutate(
    is_501c3 = as.integer(subsection_code) == 3L,
    is_charity = is_501c3 & !(foundation_code %in% c("2", "3", "4")),
    is_human_services = nteev2_subsector %in% "HMS",
    ruling_year = as.integer(substr(as.character(ruling_date), 1, 4)),
    on_registry_2026 = last_year_in_bmf >= 2026
  )

# One row per organization in either place, with its type letter.
type_letters <- dplyr::bind_rows(
  registry_tn |> dplyr::select(ein9, ntee_code_clean),
  registry_similar_metros |> dplyr::select(ein9, ntee_code_clean)
) |>
  dplyr::distinct(ein9, .keep_all = TRUE) |>
  dplyr::transmute(ein9, type_letter = substr(ntee_code_clean, 1, 1))

#' Count human services charities in the 2026 BMF by type
#'
#' @param registry A registry table with `ein9`, `is_charity`,
#'   `is_human_services` and `on_registry_2026`.
#' @param place_name Text label for the place, used in the column names.
#' @return A tibble with one row per type letter: the count and the percent
#'   of all human services charities in that place.
#' @details Hospitals and universities are not human services, so no
#'   separate exclusion is needed.
count_human_services_types <- function(registry, place_name) {
  type_counts <- registry |>
    dplyr::filter(is_charity, is_human_services, on_registry_2026) |>
    dplyr::inner_join(type_letters, by = "ein9") |>
    dplyr::count(type_letter, name = "organizations") |>
    dplyr::mutate(share_pct = round(100 * organizations / sum(organizations), 1)) |>
    dplyr::rename_with(~ paste(place_name, .x, sep = "_"), c(organizations, share_pct))

  return(type_counts)
}

# G1. Registered human services charities by type, with 2023 filers and
# spending for Davidson (full 990 and 990-EZ together, as in section D).
davidson_type_spending <- expenses_2023 |>
  dplyr::filter(is_human_services) |>
  dplyr::inner_join(type_letters, by = "ein9") |>
  dplyr::group_by(type_letter) |>
  dplyr::summarise(
    davidson_filers_2023 = dplyr::n(),
    davidson_full_990_filers = sum(source_form == "990"),
    davidson_median_spending = stats::median(total_expenses),
    davidson_total_spending = sum(total_expenses),
    .groups = "drop"
  )

human_services_types <- count_human_services_types(davidson_registry, "davidson") |>
  dplyr::full_join(count_human_services_types(registry_similar_metros, "similar_metros"), by = "type_letter") |>
  dplyr::full_join(davidson_type_spending, by = "type_letter") |>
  dplyr::mutate(type = human_services_type_names[type_letter]) |>
  dplyr::arrange(dplyr::desc(davidson_organizations)) |>
  dplyr::select(type, type_letter, dplyr::everything())

cat("\n== G1. Human services charities in the 2026 BMF by type; Davidson filers and spending, tax year 2023 (full 990 and 990-EZ) ==\n")
print(as.data.frame(human_services_types))
write.csv(human_services_types, file.path(output_dir, "chart_g1_human_services_types.csv"), row.names = FALSE)

# G2. Recognitions in 2025 against the average year from 2014 to 2021.
# Like section B, this counts every exempt organization still in the 2026
# BMF, not only public charities.
#' Compare 2025 recognitions with the 2014 to 2021 yearly average
#'
#' @param registry A registry table with `ruling_year` and
#'   `on_registry_2026`.
#' @param place_name Text label for the place.
#' @return A one-row tibble: the yearly average for 2014 to 2021, the 2025
#'   count, and the 2025 count divided by that average.
compare_recent_recognitions <- function(registry, place_name) {
  recognitions <- registry |>
    dplyr::filter(on_registry_2026) |>
    dplyr::summarise(
      place = place_name,
      average_per_year_2014_2021 = sum(ruling_year %in% 2014:2021) / 8,
      recognized_2025 = sum(ruling_year == 2025L, na.rm = TRUE)
    ) |>
    dplyr::mutate(ratio_2025_to_average = round(recognized_2025 / average_per_year_2014_2021, 2))

  return(recognitions)
}

recognition_comparison <- dplyr::bind_rows(
  compare_recent_recognitions(davidson_registry, "Davidson"),
  compare_recent_recognitions(registry_similar_metros, "Similar metros")
)

cat("\n== G2. Recognitions in 2025 against the 2014 to 2021 yearly average, all exempt organizations in the 2026 BMF ==\n")
print(as.data.frame(recognition_comparison))
write.csv(recognition_comparison, file.path(output_dir, "chart_g2_recognition_comparison.csv"), row.names = FALSE)

# G3. Median spending by place, tax year 2023. Full Form 990 filers only,
# because the comparison panel holds e-filed full 990s. "Rest of the
# country" leaves out the Nashville metro, the similar metros and the rest
# of Tennessee.
panel_2023_by_place <- panel_charities |>
  dplyr::filter(tax_year == 2023L) |>
  dplyr::mutate(place = dplyr::case_when(
    grp == "Nashville" & geo_county_fips == davidson_fips ~ "Davidson",
    grp == "Peer metros" ~ "Similar metros",
    grp == "Rest of US" ~ "Rest of the country",
    TRUE ~ NA_character_
  )) |>
  dplyr::filter(!is.na(place)) |>
  dplyr::left_join(government_grants |> dplyr::filter(tax_year == 2023L) |> dplyr::select(ein9, govt_grants), by = "ein9") |>
  dplyr::left_join(type_letters, by = "ein9")

median_spending_by_place <- dplyr::bind_rows(
  panel_2023_by_place |> dplyr::mutate(population = "All charities"),
  panel_2023_by_place |> dplyr::filter(focus == "HMS") |> dplyr::mutate(population = "Human services")
) |>
  dplyr::filter(!is.na(exp_total), exp_total > 0) |>
  dplyr::group_by(population, place) |>
  dplyr::summarise(filers = dplyr::n(), median_spending = stats::median(exp_total), .groups = "drop")

cat("\n== G3. Median spending by place, tax year 2023, full-990 charities excl. hospitals and universities ==\n")
print(as.data.frame(median_spending_by_place))
write.csv(median_spending_by_place, file.path(output_dir, "chart_g3_median_spending_by_place.csv"), row.names = FALSE)

# G4. Housing and shelter charities, Davidson against similar metros, tax
# year 2023, full Form 990 filers. Government grants are line 1e, as in
# section E; a return with no grants entry counts as zero.
housing_by_place <- panel_2023_by_place |>
  dplyr::filter(focus == "HMS", type_letter == "L", place != "Rest of the country") |>
  dplyr::group_by(place) |>
  dplyr::summarise(
    filers = dplyr::n(),
    median_spending = stats::median(exp_total[exp_total > 0], na.rm = TRUE),
    share_reporting_govt_grants_pct = round(100 * mean(govt_grants > 0, na.rm = TRUE)),
    govt_grants_share_of_revenue_pct = round(100 * sum(govt_grants, na.rm = TRUE) / sum(rev_total[!is.na(govt_grants)], na.rm = TRUE), 1),
    .groups = "drop"
  )

cat("\n== G4. Housing and shelter charities, tax year 2023, full-990 filers ==\n")
print(as.data.frame(housing_by_place))
write.csv(housing_by_place, file.path(output_dir, "chart_g4_housing_by_place.csv"), row.names = FALSE)

cat("\ncharts written to output/: chart_b, chart_c, chart_d, chart_d3, chart_e, chart_f (PNG) with CSV tables; section G tables as CSV\n")
