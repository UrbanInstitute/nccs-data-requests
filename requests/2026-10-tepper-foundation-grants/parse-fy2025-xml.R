suppressPackageStartupMessages({library(xml2); library(dplyr)})
doc <- xml2::read_xml("xml-dl/tepper.xml"); xml2::xml_ns_strip(doc)
grp <- xml2::xml_find_all(doc, "//GrantOrContributionPdDurYrGrp")
txt <- function(node, path) { v <- xml2::xml_text(xml2::xml_find_first(node, path)); ifelse(is.na(v), NA_character_, v) }
grants <- tibble::tibble(
  tax_year = 2024L,
  recipient = dplyr::coalesce(sapply(grp, txt, ".//RecipientBusinessName/BusinessNameLine1Txt"), sapply(grp, txt, ".//RecipientPersonNm")),
  city = sapply(grp, txt, ".//RecipientUSAddress/CityNm"),
  state = sapply(grp, txt, ".//RecipientUSAddress/StateAbbreviationCd"),
  zip = sapply(grp, txt, ".//RecipientUSAddress/ZIPCd"),
  amount = as.numeric(sapply(grp, txt, ".//Amt")),
  purpose = sapply(grp, txt, ".//GrantOrContributionPurposeTxt")
) |> dplyr::arrange(dplyr::desc(amount))
part_one <- as.numeric(xml2::xml_text(xml2::xml_find_first(doc, "//ContriPaidRevAndExpnssAmt")))
cat("grants", nrow(grants), "schedule total", sum(grants$amount), "part I line 25", part_one, "diff", sum(grants$amount) - part_one, "\n")
stopifnot(sum(grants$amount) == part_one)
grants$recipient_key <- toupper(grants$recipient)
food_pattern <- "FOOD|HARVEST|FEEDING|NOURISH|KITCHEN|LOAVES|FARM TRUST|MEALS|PANTRY|HUNGER|SOUP|FULFILL|LUNCH BREAK|GROW A ROW"
grants$food <- grepl(food_pattern, grants$recipient_key)
options(width=200)
cat("--- summary ---\n"); print(grants |> summarise(total=sum(amount), nj=sum(amount[state=="NJ"]), nj_n=sum(state=="NJ"), nj_pct=round(100*nj/total,1), nj_food=sum(amount[state=="NJ"&food]), nj_food_n=sum(state=="NJ"&food), food_all=sum(amount[food])) |> as.data.frame())
cat("--- top 10 ---\n"); print(grants |> select(recipient, state, amount) |> head(10) |> as.data.frame(), row.names=FALSE)
cat("--- NJ food ---\n"); print(grants |> filter(state=="NJ", food) |> select(recipient, city, amount) |> as.data.frame(), row.names=FALSE)
cat("--- NJ top non-food ---\n"); print(grants |> filter(state=="NJ", !food) |> select(recipient, city, amount) |> head(12) |> as.data.frame(), row.names=FALSE)
cat("--- blue meridian ---\n"); print(grants |> filter(grepl("MERIDIAN", recipient_key)) |> select(recipient, amount) |> as.data.frame(), row.names=FALSE)
dest <- "/Users/thiyaghessanpoongundranar/code/nccs/nccs-data-requests/requests/2026-10-tepper-foundation-grants/data/deliverable"
write.csv(grants |> select(-recipient_key, -food), file.path(dest, "tepper-foundation-grants-fy2025-irs-batch-09a.csv"), row.names=FALSE)
