---
title: >-
  Two related private foundations' grant portfolios from their 990-PFs: where
  the money goes, and a candidate match for a large gift
date: 2026-10-23T00:00:00.000Z
description: >-
  Grants paid by The Tepper Foundation (2011 to 2023) and the David and Nicole
  Tepper Charitable Foundation (2020 to 2025), read from the IRS 990-PF e-file,
  with a note on a candidate match for a large gift to a Form 990 filer.
draft: true
format: gfm
knitr:
  opts_chunk:
    dev: png
type: analysis
categories:
  - efile
  - private-foundations
author:
  - id: thiya
citation:
  container-title: National Center for Charitable Statistics
  volume: 1
  issue: 1
---


## The ask

> For two related private foundations, The Tepper Foundation (EIN
> 22-3500313, New York) and the David and Nicole Tepper Charitable
> Foundation (EIN 85-2618674, Short Hills, New Jersey): every grant made
> in New Jersey, which of those went to charitable food organizations,
> and how New Jersey fits in each overall portfolio. Also: explain a
> \$28 million “anonymous” donation to Blue Meridian Partners seen on a
> 2024 Form 990.

## Data

Both foundations file Form 990-PF. Grants paid are itemized in Part XV
(Part XIV on the 2023 form; the e-file table keeps the `PF-P15` name).
`build-grants.R` takes an EIN and a year range, pulls that schedule and
Part I from the public `efilepf_v3_1` parquet tables with DuckDB, and
checks that the schedule total equals Part I line 25 for every e-filed
tax year. It stops with an error if any year differs (every year matches
to the dollar for both foundations). It then writes one deliverable CSV
per foundation. Reads are pinned in `_pins.csv`.

Coverage: the Short Hills foundation has e-filed 2020 to 2025. The
Tepper Foundation’s year ends November 30, and the tables label a return
by the calendar year its period begins, so its “tax year 2023” is
December 2023 to November 2024. Its return for December 2024 to November
2025 was published by the IRS in batch 2026_TEOS_XML_09A on 2026-10-21,
twelve days after the `efilepf_v3_1` build, so it is absent from the
tables. It was pulled as a single XML from the IRS zip
(`fetch-irs-xml-from-zip.py`), parsed with `parse-fy2025-xml.R`, which
stops with an error unless the schedule total equals Part I line 25 (the
two are equal), and written to its own CSV; it is not merged into the
2011 to 2023 file. The fetch command is at the top of
`parse-fy2025-xml.R`. Tax year 2025 is only in `efilepf_v3_1`;
`efilepf_v2_3` stops at 2024 and returns identical rows for 2020 to
2024. The Tepper Foundation’s 2019 to 2021 returns list recipients in
title case, so recipient roll-ups fold case.

## Findings: The Tepper Foundation (2011 to 2023)

``` r
tf_food_pattern <- "FOOD|HARVEST|FEEDING|NOURISH|KITCHEN|LOAVES|FARM TRUST|MEALS|PANTRY|HUNGER|SOUP|FULFILL|LUNCH BREAK|GROW A ROW"
grants_tf <- grants_tf |> mutate(food = grepl(tf_food_pattern, recipient_key))
grants_tf |>
  group_by(tax_year) |>
  summarise(
    grants = n(),
    total = sum(amount),
    new_jersey = sum(amount[state == "NJ"]),
    nj_share = round(100 * new_jersey / total, 1),
    nj_food = sum(amount[state == "NJ" & food]),
    nj_food_share_of_nj = round(100 * nj_food / new_jersey, 1)
  ) |>
  kable()
```

| tax_year | grants |    total | new_jersey | nj_share | nj_food | nj_food_share_of_nj |
|---------:|-------:|---------:|-----------:|---------:|--------:|--------------------:|
|     2011 |     39 |  5867597 |    2052160 |     35.0 |  668487 |                32.6 |
|     2012 |     41 |  5887720 |    2557325 |     43.4 |  597782 |                23.4 |
|     2013 |     12 | 13750728 |    1090500 |      7.9 |       0 |                 0.0 |
|     2014 |     28 | 18193802 |    3401300 |     18.7 |  450000 |                13.2 |
|     2015 |     27 | 17856750 |    2140250 |     12.0 |  150000 |                 7.0 |
|     2016 |     34 | 26073908 |    1638400 |      6.3 |  100000 |                 6.1 |
|     2017 |     31 | 33074977 |    1644350 |      5.0 |  110000 |                 6.7 |
|     2018 |     55 | 12470375 |    2489375 |     20.0 |  755000 |                30.3 |
|     2019 |     46 | 41174348 |    4426000 |     10.7 |   25000 |                 0.6 |
|     2020 |     85 | 25522250 |    4274750 |     16.7 | 1660000 |                38.8 |
|     2021 |    109 | 58453464 |    4924158 |      8.4 | 1775000 |                36.0 |
|     2022 |    129 | 65331679 |    8510000 |     13.0 | 2140000 |                25.1 |
|     2023 |    148 | 87001136 |   10489850 |     12.1 | 1835000 |                17.5 |

``` r
grants_tf |>
  group_by(state) |>
  summarise(grants = n(), total = sum(amount), .groups = "drop") |>
  mutate(share = round(100 * total / sum(total), 1)) |>
  arrange(desc(total)) |>
  head(8) |>
  kable()
```

| state | grants |     total | share |
|:------|-------:|----------:|------:|
| NY    |    163 | 208782142 |  50.8 |
| PA    |     40 |  82866105 |  20.2 |
| NJ    |    319 |  49638418 |  12.1 |
| DC    |     45 |  16160125 |   3.9 |
| NC    |     59 |  13316900 |   3.2 |
| IL    |     13 |  12545994 |   3.1 |
| MA    |     28 |   6351000 |   1.5 |
| CA    |     18 |   5115000 |   1.2 |

``` r
grants_tf |>
  group_by(recipient_key, state) |>
  summarise(total = sum(amount), .groups = "drop") |>
  mutate(share = round(100 * total / sum(total), 1)) |>
  arrange(desc(total)) |>
  head(10) |>
  kable()
```

| recipient_key                           | state |     total | share |
|:----------------------------------------|:------|----------:|------:|
| BLUE MERIDIAN                           | NY    | 137568879 |  33.5 |
| CARNEGIE MELLON UNIVERSITY              | PA    |  70624105 |  17.2 |
| ROBIN HOOD FOUNDATION                   | NY    |  11788607 |   2.9 |
| THE JEWISH FEDERATIONS OF NORTH AMERICA | NY    |  10177350 |   2.5 |
| FEEDING AMERICA                         | IL    |   9795994 |   2.4 |
| SINGLE STOP USA                         | NY    |   7700000 |   1.9 |
| NATIONAL PHILANTHROPIC TRUST            | PA    |   7269000 |   1.8 |
| ANTI DEFAMATION LEAGUE                  | NY    |   7050000 |   1.7 |
| BETTER EDUCATION INSTITUTE INC          | NJ    |   5797425 |   1.4 |
| AMERICAN FRIENDS SERVICE CENTER         | NJ    |   5735000 |   1.4 |

New Jersey food organizations, provisional name match (same caveat as
below; Fulfill is the renamed Food Bank of Monmouth and Ocean Counties
and Lunch Break is a Red Bank soup kitchen, both added by hand):

``` r
grants_tf |>
  filter(state == "NJ", food) |>
  group_by(recipient_key) |>
  summarise(years = paste(sort(unique(tax_year)), collapse = ", "), total = sum(amount), .groups = "drop") |>
  arrange(desc(total)) |>
  kable()
```

| recipient_key | years | total |
|:---|:---|---:|
| COMMUNITY FOOD BANK OF NJ | 2017, 2018, 2019, 2020, 2021, 2022, 2023 | 3442500 |
| COMMUNITY FOODBANK OF NJ | 2011, 2012 | 991269 |
| FOOD BANK OF MONMOUTH & OCEAN COUNTIES | 2011, 2012, 2014, 2015, 2016, 2022, 2023 | 950000 |
| LUNCH BREAK | 2018, 2020, 2021, 2022, 2023 | 830000 |
| FOOD BANK OF SOUTH JERSEY | 2011, 2012, 2018, 2020, 2021, 2022, 2023 | 748750 |
| NOURISH NJ | 2021, 2022, 2023 | 710000 |
| FULFILL | 2018, 2020, 2021 | 473750 |
| AMERICAS GROW A ROW | 2022, 2023 | 450000 |
| INTERFAITH FOOD PANTRY | 2018, 2020, 2021, 2022, 2023 | 330000 |
| CENTER FOR FOOD ACTION | 2020, 2021, 2022, 2023 | 225000 |
| TONI’S KITCHEN | 2021, 2022, 2023 | 210000 |
| CATHEDRAL SOUP KITCHEN INC | 2020, 2021, 2022, 2023 | 195000 |
| COALITION FOR FOOD AND HEALTH EQUITY | 2023 | 180000 |
| TRENTON AREA SOUP KITCHEN | 2022, 2023 | 170000 |
| FRANKLIN TOWNSHIP FOOD BANK | 2022, 2023 | 120000 |
| CATHEDRAL KITCHEN | 2015 | 100000 |
| MOVE FOR HUNGER | 2022 | 30000 |
| COMMUNITY SOUP KITCHEN & OUTREACH CTR | 2020 | 25000 |
| COMMUNITY SOUP KITCHEN AND OUTREACH CENTER INC | 2018 | 25000 |
| FEEDING MIDDLESEX COUNTY | 2020 | 25000 |
| THE FOOD BANK NETWORK OF SOMERSET | 2023 | 25000 |
| WEST ORANGE FOOD PANTRY | 2020 | 10000 |

``` r
grants_tf |>
  filter(state == "NJ", !food) |>
  group_by(recipient_key) |>
  summarise(years = paste(sort(unique(tax_year)), collapse = ", "), total = sum(amount), .groups = "drop") |>
  arrange(desc(total)) |>
  head(15) |>
  kable()
```

| recipient_key | years | total |
|:---|:---|---:|
| BETTER EDUCATION INSTITUTE INC | 2011, 2012, 2013, 2014, 2015, 2016, 2017, 2018, 2019, 2020 | 5797425 |
| AMERICAN FRIENDS SERVICE CENTER | 2014, 2015, 2016, 2017, 2018, 2019, 2020, 2021, 2022 | 5735000 |
| COMMUNITY FOUNDATION OF NJ | 2019, 2020, 2022, 2023 | 3920000 |
| JEWISH COMMUNITY FDN OF GREATER MW NJ | 2022, 2023 | 3000000 |
| RUTGERS UNIVERSITY | 2019, 2021, 2022, 2023 | 1400000 |
| JEWISH FEDERATION OF GREATER METROWEST NJ | 2014, 2015, 2016, 2017, 2018 | 1350000 |
| HOMEFRONT INC | 2014, 2015, 2016, 2020, 2021, 2022, 2023 | 1315000 |
| AMERICAN FRIENDS SERVICE COMMITTEE | 2023 | 1070500 |
| UNITED JEWISH APPEAL OF METROWEST | 2011, 2012 | 800121 |
| UNITED WAY OF NORTHERN NJ | 2022, 2023 | 800000 |
| NJ COUNCIL OF COUNTY COLLEGES | 2021, 2022, 2023 | 733000 |
| TEPPER FAMILY DONOR ADVISORY FUND | 2011, 2012 | 649095 |
| NEW JERSEY TUTORING CORPS | 2022, 2023 | 600000 |
| THE COLLEGE OF NEW JERSEY FOUNDATION INC | 2023 | 600000 |
| TEAM ACADEMY | 2011, 2012 | 550000 |

``` r
grants_tf |>
  filter(grepl("BLUE MERIDIAN", recipient_key)) |>
  select(tax_year, recipient, amount) |>
  kable()
```

| tax_year | recipient     |   amount |
|---------:|:--------------|---------:|
|     2016 | BLUE MERIDIAN |  2332360 |
|     2017 | BLUE MERIDIAN |  3838000 |
|     2018 | BLUE MERIDIAN |  3005000 |
|     2019 | Blue Meridian | 19002000 |
|     2020 | Blue Meridian | 12331000 |
|     2021 | Blue Meridian | 35217240 |
|     2022 | BLUE MERIDIAN | 33555766 |
|     2023 | BLUE MERIDIAN | 28287513 |

## Findings: David and Nicole Tepper Charitable Foundation (2020 to 2025)

## Findings

``` r
grants |>
  group_by(tax_year) |>
  summarise(
    grants = n(),
    total = sum(amount),
    new_jersey = sum(amount[state == "NJ"]),
    nj_share = round(100 * new_jersey / total, 1)
  ) |>
  kable()
```

| tax_year | grants |    total | new_jersey | nj_share |
|---------:|-------:|---------:|-----------:|---------:|
|     2020 |      9 |   283890 |      30000 |     10.6 |
|     2021 |     25 |  2921443 |     215000 |      7.4 |
|     2022 |     34 |  6702566 |     125000 |      1.9 |
|     2023 |     37 |  8510018 |      75000 |      0.9 |
|     2024 |     51 | 12917323 |      40000 |      0.3 |
|     2025 |     46 | 21528189 |      80000 |      0.4 |

``` r
grants |>
  filter(state == "NJ") |>
  select(tax_year, recipient, city, amount) |>
  kable()
```

| tax_year | recipient                         | city                  | amount |
|---------:|:----------------------------------|:----------------------|-------:|
|     2020 | DANCE FOR THE CURE                | HILLSBOROUGH TOWNSHIP |  20000 |
|     2020 | BRIDGEWATER-RARITAN HIGH SCHOOL   | BRIDGEWATER TOWNSHIP  |  10000 |
|     2021 | AMERICAN NATIONAL RED CROSS       | PRINCETON             | 125000 |
|     2021 | COMMUNITY FOOD BANK OF NJ         | HILLSIDE              |  50000 |
|     2021 | DANCE FOR THE CURE                | HILLSBOROUGH TOWNSHIP |  25000 |
|     2021 | TROOP 17                          | SHORT HILLS           |  15000 |
|     2022 | COMMUNITY FOOD BANK OF NJ         | HILLSIDE              |  50000 |
|     2022 | RUTGERS UNIVERSITY - HOPE CENTER  | PLAINFIELD            |  50000 |
|     2022 | DANCE FOR THE CURE                | HILLSBOROUGH TOWNSHIP |  25000 |
|     2023 | RUTGERS UNIVERSITY FOUNDATION     | NEW BRUNSWICK         |  50000 |
|     2023 | DANCE FOR THE CURE INC            | HILLSBOROUGH          |  25000 |
|     2024 | DANCE FOR THE CURE INC            | HILLSBOROUGH          |  30000 |
|     2024 | ST ROSE OF LIMA CHURCH (TROOP 17) | SHORT HILLS           |  10000 |
|     2025 | RUTGERS UNIVERSITY FOUNDATION     | NEW BRUNSWICK         |  50000 |
|     2025 | DANCE FOR THE CURE INC            | HILLSBOROUGH          |  30000 |

Food organizations. This is a **provisional name match** (food bank,
harvest, feeding, kitchen, nourish, loaves, farm trust, plus Action
Pathways, which the 2025 filing itself labels Second Harvest Food Bank
of Southeast NC). Every grant is recorded as general support, so purpose
cannot refine it. Charlotte Rescue Mission (\$350,000 in 2022) is
excluded: its stated mission is addiction recovery, not food
distribution. No recipient has been checked against NTEE codes.

``` r
food_pattern <- "FOOD|HARVEST|FEEDING|NOURISH|KITCHEN|LOAVES|FARM TRUST|ACTION PATHWAYS"
grants |>
  mutate(food = grepl(food_pattern, recipient)) |>
  group_by(tax_year) |>
  summarise(
    food_grants = sum(food),
    food_total = sum(amount[food]),
    food_share = round(100 * food_total / sum(amount), 1)
  ) |>
  kable()
```

| tax_year | food_grants | food_total | food_share |
|---------:|------------:|-----------:|-----------:|
|     2020 |           0 |          0 |        0.0 |
|     2021 |           5 |     425000 |       14.5 |
|     2022 |           5 |     437900 |        6.5 |
|     2023 |           2 |     210000 |        2.5 |
|     2024 |          15 |    4285250 |       33.2 |
|     2025 |          14 |   11640600 |       54.1 |

``` r
grants |>
  group_by(state) |>
  summarise(grants = n(), total = sum(amount), .groups = "drop") |>
  mutate(share = round(100 * total / sum(total), 1)) |>
  arrange(desc(total)) |>
  head(8) |>
  kable()
```

| state | grants |    total | share |
|:------|-------:|---------:|------:|
| NC    |     96 | 30178083 |  57.1 |
| FL    |     27 |  7349500 |  13.9 |
| SC    |     15 |  6265275 |  11.9 |
| CA    |      7 |  1860000 |   3.5 |
| NY    |     11 |  1827500 |   3.5 |
| DC    |      5 |  1810000 |   3.4 |
| CT    |      2 |  1025000 |   1.9 |
| NJ    |     15 |   565000 |   1.1 |

## Takeaways

- **The Tepper Foundation** is the larger vehicle by far: \$410.7
  million across 784 grants in 13 years, rising to \$87.0 million
  in 2023. A third of all dollars went to Blue Meridian Partners and a
  sixth to Carnegie Mellon University. New Jersey received \$49.6
  million (12 percent), spread over 136 distinct recipient names, and NJ
  giving has grown to about \$10 million a year in 2022 and 2023.
- Within New Jersey, charitable food organizations are a steady core: 22
  distinct recipient names and \$10.3 million over the period, about a
  fifth to a third of NJ dollars in most years. Some organizations
  appear under more than one name: Fulfill is the renamed Food Bank of
  Monmouth and Ocean Counties, and Community Food Bank of New Jersey,
  Cathedral Kitchen and Community Soup Kitchen each appear under two
  spellings. Combining those four leaves at most 18 organizations. The
  dollar total does not depend on this. Community Food Bank of New
  Jersey is funded every year since 2017 (\$3.4 million since then,
  \$4.4 million including 2011 and 2012), and the 2022 and 2023 lists
  reach a dozen regional food banks, pantries, and soup kitchens.
- The year ending November 2025 (from the IRS zip, not the tables): 172
  grants, \$108.7 million, of which \$41.9 million to Blue Meridian
  Partners, \$14.5 million (13 percent) to New Jersey, and \$2.1 million
  to 15 New Jersey food organizations led by Community Food Bank of New
  Jersey (\$525,000).
- **The \$28 million to Blue Meridian has a candidate match, not a
  confirmed one.** The Tepper Foundation reported a \$28,287,513 grant
  to Blue Meridian on its return for December 2023 to November 2024 (tax
  year 2023), after \$33.6 million in 2022 and \$35.2 million in 2021.
  The Form 990 that shows the anonymous donation covers Blue Meridian’s
  year from October 2024 to September 2025. The two periods share only
  October and November 2024, and The Tepper Foundation’s next return
  (December 2024 to November 2025) reports a further \$41.9 million to
  Blue Meridian. Blue Meridian’s list of contributors (Schedule B) is
  restricted in the public e-file. The match therefore rests on a
  similar amount and the same recipient on the donor’s own return. No
  public record links this grant to the anonymous donation.
- **The Short Hills foundation**: giving is Carolinas-centred: North
  Carolina takes the largest share of all dollars across 2020 to 2025
  (see the state table), Florida second, New Jersey about 1 percent.
- The only New Jersey food organization funded is Community Food Bank of
  New Jersey, \$50,000 in each of 2021 and 2022, nothing since.
- Food assistance is the foundation’s largest theme by 2025 (roughly
  half of the year on the provisional match), all of it outside New
  Jersey.
- The Short Hills foundation’s 990-PF lists no Blue Meridian grant in
  any year; its largest single grant is \$2.75 million.

------------------------------------------------------------------------

*Reproducibility: run `build-grants.R` once per EIN (arguments in its
header); it reads the vintages pinned in `_pins.csv`. See ADR 0024 /
0025 in `nccs-contracts`.*
