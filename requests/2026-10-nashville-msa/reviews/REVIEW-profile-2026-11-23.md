# Review of the revised Davidson County profile

Reviewed 2026-11-23. The Box file was copied to a temporary directory and was not written to. No analysis script was rerun and nothing was committed. This review reads insertions as accepted and deletions as removed, including deleted table rows and paragraph marks. All 60 comment records in the current file were read, including replies and duplicated/moved threads; this is not a count of independent reviewer requests.

The spending table has five deleted rows and the foundation table has six deleted rows. Neither is present in the accepted document. The old cumulative spending chart and its caption are also deleted. The replacement boxplot is present, with four correct median labels and filer counts. Empty bullets associated with deleted paragraphs are not findings. Table references and captions for the surviving recognition, exit, grants and workforce charts have corresponding objects.

Most numerical values match. The main problems are the interpretation of missing returns, the scope of funding totals, and changes between filing populations that the text does not explain. Findings below are ordered by seriousness. Locations use section headings, paragraph openings and table positions, so they do not depend on Word pagination. Organization names are omitted from quotations and findings (source filenames are retained); a ranked funder row means its numbered data row, excluding the header.

## Findings

### 1. Missing returns do not establish that most organizations are small or late

**Where and quotation:** “How many organizations there are, and how many file”: “Most do not file a return with financial information due to their low receipt amount.” The second summary bullet says the filing count “tells us that most public charities in Nashville are small.” The author's reply to “Does this mean organizations that have never filed?” says: “It means organizations that owe a 2023 return but had not filed it when we pulled the data.”

**Problem:** The registry/return comparison cannot establish either the reason for an unseen return or whether that organization owed a financial return. The reply contradicts the correct caveat directly below the coverage table. Postcard filers, filing-exempt bodies, missing/late returns and later recognitions cannot be separated by this count. Filing a full 990 also does not prove an organization was required to use it.

**Evidence:** `output/chart_a_coverage_ty2023.csv` gives 3,306 unseen returns among 5,146 organizations. `output/chart_a1b_recognized_after_2023.csv` gives 806 later recognitions among those 3,306, and 722 among the 2,869 public charities with no return seen. The table therefore includes organizations for which a 2023 obligation is not established. [IRS filing exceptions](https://www.irs.gov/charities-non-profits/annual-exempt-organization-return-who-must-file) include churches and eligible postcard filers.

**Confidence:** Certain.

**Smallest fix:** Use this qualification in the narrative and reply: “No 2023 financial return was observed for most registered organizations, but these data cannot establish why.”

### 2. The 77 small grant totals are to listed recipients, not total giving

**Where and quotation:** Note under the annual funders table: “Most are small family foundations: of the 167 in 2023, 115 were private foundations, and 77 gave less than $25,000 in total.” The author's reply repeats the family-foundation description and adds “Only 13 gave $1 million or more.”

**Problem:** All four counts match, but the dollar thresholds cover grants matched to Ecosystem Map recipients only. They do not measure each funder's total giving, resources or size. Private-foundation status does not establish family control. A reader could infer that 77 local funders gave less than $25,000 anywhere.

**Evidence:** Recomputed with `filter(f, tax_year == 2023) |> group_by(funder_ein9) |> summarise(total = sum(amount_total), pf = any(funder_is_private_foundation))`: 167 funders, 115 private foundations, 77 totals below $25,000, 13 totals at least $1 million. Here `f` is `data/funders_to_listed_grants.csv`; its recipient population is the matched list, not all grantees. Reproduction code is below.

**Confidence:** Certain about the denominator; family control could not be verified.

**Smallest fix:** “Of the 167 Davidson-based funders reporting grants to listed recipients in 2023, 115 were private foundations, 77 gave those recipients under $25,000, and 13 gave them at least $1 million.”

### 3. Apparently conflicting Davidson figures use different populations

**Where and quotation:** First summary bullet: “$632,000”; Ecosystem Map summary and comparison table: “$627,000.” Coverage table: “872” full-990 charities; workforce table: “881.” Government-grants table: “15.5%”; Ecosystem Map comparison table: “15.6%” and “35%,” versus the earlier “66 percent” reporting no grants.

**Problem:** These values reproduce, but the document does not explain why its Davidson benchmarks change. The registry comparison requires organizations to remain registered in 2026, while the e-file workforce/grant panel does not apply that same restriction. Spending percentiles also exclude zero/missing expenses and use a different returns source. These are population differences, not arithmetic errors. The first median also lacks an explicit tax-year label.

**Evidence:** `output/list_profile_vs_davidson.csv`, line 3: 872 filers, median $627,396, 35% reporting grants, 15.6% aggregate grant share. `output/chart_e_govt_grant_share_2020_2023.csv`, line 5: 881 filers, 302 reporting grants, 15.5% share. Directly filtering the 2023 Davidson e-file panel to the current charity registry returned 872 records and median $627,396; the nine other panel records explain the 881 count. Positive-spending e-file medians returned $632,254 for 877 records; the combined-return expense table has 875 records with the same median.

**Confidence:** Certain.

**Smallest fix:** Add: “The 2023 registry comparison includes only charities still registered in 2026; the e-file panel and positive-spending comparisons use different filer populations, so their counts and benchmarks differ.”

### 4. Recognition counts are surviving registrations, not all historical starts or a steady annual increase

**Where and quotation:** Summary: “More new nonprofits are being recognized each year in Davidson.” Recognition table: “Organizations recognized.” Narrative: “between 130 and 200 new Davidson organizations a year from 2014 to 2021.”

**Problem:** The source counts organizations still on the 2026 registry, classified by recognition year. It excludes organizations no longer registered and does not measure all historical recognitions or actual openings. The chart states this, but the summary and table do not. Counts also fluctuate before 2022. The exact 2014-2021 range is 127-195, as the table correctly says; “130 to 200” is approximate and needs to be marked as such. “From 2014 to the present” also overstates a table ending in 2025.

**Evidence:** Aggregating `output/chart_b_starts_by_ruling_year.csv` by `ruling_year` returned 195, 157, 131, 132, 127, 184, 162, 159, 248, 266, 324 and 347 for 2014-2025, totaling 2,432. `profile-charts.R`, lines 206-212, filters `on_registry_2026`. Human-services counts are 47, 43, 85, 79, 92 and 95 in 2020-2025, so that series also does not rise every year.

**Confidence:** Certain.

**Smallest fix:** “Among organizations still registered in 2026, annual recognition counts ranged from 127 to 195 in 2014-2021 and rose each year from 248 in 2022 to 347 in 2025.”

### 5. The grants summary compares revenue shares, not amounts received by all human-services charities

**Where and quotation:** Summary: “Human services charities in Davidson report less government grant money than their peers.” It continues: “About two in three Davidson charities reported no government grants at all in 2023.”

**Problem:** A lower share of total revenue does not establish a lower dollar amount. The analysis covers full-990 filers with matched government-grant data, not all registered charities. The paragraph also changes from human services to all charities without making that switch explicit. The percentages themselves are correct.

**Evidence:** `output/chart_e_govt_grant_share_2020_2023.csv`, lines 17, 21 and 25: human-services aggregate revenue shares 15.7%, 21.6%, 23.8%. For all Davidson charities in the matched full-990 sample, `100 * (1 - 302/881)` returns 65.72077%; for human services, `100 * (1 - 90/249)` returns 63.85542%. The all-charity peer and rest-of-US results are 71.04472% and 66.97490%.

**Confidence:** Certain.

**Smallest fix:** “Among full-990 human-services filers, government grants were a smaller share of revenue in Davidson than in the comparison groups; across all Davidson charities in the matched full-990 sample, about two-thirds reported none.”

### 6. The COVID explanation for the 2020 total is not established

**Where and quotation:** “Who funds whom”: “The high total in 2020 comes from one funder's COVID-19 relief grants.”

**Problem:** The saved totals show an increase, but do not establish this causal explanation. The largest funder's purpose fields do not identify COVID relief. Several funders contribute materially to the increase. Also, 2020 is not the largest annual dollar total in the table; 2023 is higher.

**Evidence:** Grouping `data/funders_to_listed_grants.csv` by funder and year returned a total 2019-2020 increase of $25,691,079; the largest individual increase was $10,277,682, or 40.0%, followed by $5,891,510 and $3,772,500. Searching `purpose` for `covid|coronavirus|pandemic` found no such amount for the largest 2020 funder. Annual totals were $60,338,015 in 2020 and $63,402,615 in 2023. A blank or nonspecific purpose is not evidence that relief did not occur.

**Confidence:** Unsure about the underlying relief claim; certain that the supplied evidence does not establish it. A return annotation, grant-program record or other original source tying the specified grants to COVID relief would settle it.

**Smallest fix:** “Reported grants to listed recipients rose from $34.6 million in 2019 to $60.3 million in 2020, with increases across several funders.”

### 7. The e-filing explanation needs a narrower rule and a less certain causal claim

**Where and quotation:** Annual funders note and author reply: “The lower count for 2019 mostly reflects reporting: private foundations were first required to file electronically for 2020.”

**Problem:** Calendar-year 2020 is the first year of the broad mandate for calendar-year filers, but some foundations already faced an e-filing requirement. The general effective date is tax years beginning after July 1, 2019. The rule makes a reporting effect plausible; these files do not quantify whether it explains “mostly” of the increase from 130 to 170 observed funders.

**Evidence:** [IRS e-filing requirement](https://www.irs.gov/charities-non-profits/exempt-organizations-annual-reporting-requirements-filing-procedures-certain-organizations-required-to-file-electronically), paragraphs beginning “Effective” and “For tax-exempt organizations,” gives that effective date, retains prior requirements, and identifies calendar-year 2020 onward. [IRS Form 990-PF history](https://www.irs.gov/charities-non-profits/private-foundations/private-foundation-annual-return) describes an earlier requirement for foundations with a high return-filing volume. `output/profile-funders.txt`, lines 10-11, establishes the observed counts, not the size of the reporting effect.

**Confidence:** Certain about the filing rule; unsure about “mostly.” A comparison including 2019 paper filings would settle the attribution.

**Smallest fix:** “The broader e-filing mandate applied to tax years beginning after July 1, 2019, including calendar-year 2020, so the lower observed 2019 count may partly reflect reporting coverage.”

### 8. The postcard description is categorical and uses the wrong boundary

**Where and quotation:** About the data: “Organizations with receipts under $50,000 file only a postcard.” Data Limitations: “Organizations under $50,000 in receipts file no financial information. They are counted in the BMF and nowhere else.”

**Problem:** Eligible organizations normally at $50,000 or less may use the postcard, but may choose a financial return. Private foundations and some supporting organizations have different rules. The blanket wording both excludes the $50,000 boundary and wrongly says small financial-return filers cannot appear here.

**Evidence:** [IRS form-selection table](https://www.irs.gov/charities-non-profits/form-990-series-which-forms-do-exempt-organizations-file) gives the $50,000-or-less threshold and explicitly allows eligible postcard filers to choose a full return. [IRS filing exceptions](https://www.irs.gov/charities-non-profits/annual-exempt-organization-return-who-must-file) distinguishes private foundations and supporting organizations. The $200,000/$500,000 thresholds elsewhere in the document match the IRS table.

**Confidence:** Certain.

**Smallest fix:** “Most eligible organizations with gross receipts normally of $50,000 or less may file a postcard, whose lack of financial data excludes those postcard filings from the financial analysis.”

### 9. Thirteen institutions and $15.0 billion describe observed full-990 filers, not all charities' spending

**Where and quotation:** Summary: “Thirteen hospitals and universities account for most spending. They spent $10.7 billion of the $15.0 billion that all Davidson charities spent in 2023.”

**Problem:** The count is the institutions with an observed full 990, not all registered hospitals/universities. The dollar denominator is observed full-990 spending, not known total spending by all charities. The computation uses all 501(c)(3) full-990 filers, which also includes two private-foundation-classified organizations outside the excluded institutions.

**Evidence:** `output/profile-charts.txt`, section A2, reports 13 excluded filers with $10.68 billion and 874 other filers with $4.36 billion. `profile-charts.R`, lines 198-200, filters `is_501c3, source_form_2023 == "990"`, rather than `is_charity`. The rounded $15.0 billion and $10.7 billion match that calculation.

**Confidence:** Certain.

**Smallest fix:** “Among observed Davidson 501(c)(3) full-990 filers for 2023, 13 hospitals and universities reported $10.7 billion of $15.0 billion in spending.”

### 10. The absolute 2023 cutoff contradicts the specific 2024 foundation example

**Where and quotation:** Data Limitations: “Nothing after 2023.” Immediately above, the non-Davidson funder note says giving “was $701,000 in 2024.” Sources and methods lists returns through 2023 only.

**Problem:** The main panel stops at 2023, but the individual foundation example uses a released 2024 return. The note's number is correct; the blanket cutoff and source coverage are not.

**Evidence:** `output/boedecker_grants_davidson.csv`, line 6: tax year 2024, $701,000 to Davidson and $1,462,970 total; `output/profile-boedecker.txt` explicitly says 2024 is not yet in CORE but its itemized grants are available.

**Confidence:** Certain.

**Smallest fix:** “The sector comparisons stop at tax year 2023; the individual non-Davidson foundation example also uses its available 2024 grant data.”

### 11. Pass-through double counting is a possibility, not an identified flow of the same dollars

**Where and quotation:** “Who funds whom”: “Where a listed organization passes money on to another, the same dollar is counted twice.”

**Problem:** Grant relationships do not trace which incoming dollars funded outgoing grants. Two transfers can represent a pass-through, but this dataset cannot establish that the same money was passed on or quantify duplicated dollars.

**Evidence:** `data/funders_to_listed_grants.csv` contains funder, recipient, year, amount and purpose fields, with no field tracing an incoming grant into an outgoing grant. `output/profile-funders.txt`, lines 70-76, sums transfers between listed organizations, not traced funds.

**Confidence:** Certain about the limitation; individual pass-through arrangements would require grant-level documentation.

**Smallest fix:** “Transfers between listed organizations may count some pass-through funding more than once, but these data do not trace individual dollars.”

### 12. “Upper limit on closures” needs to stay within the observed filing population

**Where and quotation:** Organizations that stop filing: “These figures are an upper limit on closures, for two reasons.” Summary: “Most organizations consistently filed tax returns.”

**Problem:** The measured event is a prolonged absence from 990/990-EZ filings among prior filers. It is not an upper bound on closures throughout Davidson's nonprofit population, since postcard-only and never-observed organizations are outside the denominator. Annual exit rates also do not establish continuous filing by most registered organizations across the whole period.

**Evidence:** `output/chart_c1c_exits_three_year.csv` gives six prior-filer denominators, 1,559 through 1,614, and prolonged-absence rates 5.5%, 3.7%, 3.9%, 3.3%, 3.4%, 5.3%. These differ from the registry population of 5,146. The exit chart correctly identifies 990/990-EZ filers and warns that postcard filings are unseen.

**Confidence:** Certain about the population limitation.

**Smallest fix:** “Between 3 and 6 percent of prior-year 990/990-EZ filers met the prolonged nonfiling rule each year; these are not confirmed closures or a closure rate for all registered organizations.”

### 13. Retroactive reinstatement does not always require filing all missed returns

**Where and quotation:** Ecosystem Map revocation discussion: “For this to happen, an organization reapplies for tax-exempt status again and files the returns it missed.”

**Problem:** The statement presents a universal process and implies the five named cases are known to have followed it. IRS reinstatement procedures vary. In particular, the IRS does not require prior-year postcards for years an organization was eligible to file 990-N. The supplied analysis does not document each reinstatement application.

**Evidence:** [IRS reinstatement procedures](https://www.irs.gov/charities-non-profits/charitable-organizations/automatic-revocation-how-to-have-your-tax-exempt-status-reinstated), sections on streamlined reinstatement and prior-year returns, distinguish the processes and the postcard exception.

**Confidence:** Certain about the overgeneralization; the five specific application histories could not be verified.

**Smallest fix:** “Organizations must reapply for reinstatement, with requirements for missed returns depending on the applicable IRS procedure.”

### 14. The recipient-location sentence points to the wrong people

**Where and quotation:** Companion spreadsheet: “A recipient is counted as a Davidson recipient by where it is based, not by where its recipients are located.”

**Problem:** The last phrase implies downstream grantees determine the distinction. The intended limitation is the difference between the recipient organization's location and the location of people or communities it serves.

**Evidence:** `profile-davidson-grants.R` locates the grant recipient using EIN/BMF, Tennessee ZIP or city information; `output/profile-davidson-grants.txt`, “How recipients were located,” reports those methods. It does not locate service users or downstream recipients.

**Confidence:** Certain.

**Smallest fix:** “A grant recipient is counted as Davidson-based by its own location, not by where the people it serves live.”

### 15. The first comparison names the wrong geography

**Where and quotation:** First summary bullet: “the rest of the county” and “$453,000 nationally.”

**Problem:** “County” makes this an apparent within-Davidson comparison. The $452,600 median is the defined Rest of US comparison group, rather than a pooled national median including the other groups.

**Evidence:** The targeted 2023 positive-spending calculation returned Davidson $632,254, Peer metros $484,696 and Rest of US $452,600. The 19 named peer metros exactly match the distinct metros in the panel's peer group.

**Confidence:** Certain.

**Smallest fix:** “Among full-990 charities with positive spending in tax year 2023, excluding hospitals and universities, median expenses were $632,000 in Davidson, $485,000 in the 19 peer metros and $453,000 in the Rest of US comparison group.”

### 16. The methods omit the two supplemental university exclusions

**Where and quotation:** Sources and methods: “Hospitals and universities are identified by the classification code the BMF carries for each organization.”

**Problem:** Classification codes alone miss two universities that are excluded by identifier. A reader attempting to reproduce the exclusions from this description would retain them.

**Evidence:** `profile-charts.R`, lines 37-42, defines two `hos_uni_supplement` identifiers; lines 57-60 include these alongside the HOS/UNI codes. The one-off median calculation applied both supplemental exclusions as requested.

**Confidence:** Certain.

**Smallest fix:** “Hospitals and universities are identified by BMF classification codes, supplemented by two universities identified separately.”

### 17. The boxplot does not explain its nonstandard whiskers

**Where and quotation:** “Most organizations are small”: “The boxplotshows total spending in 2023”; the plot has no key defining the box or whiskers.

**Problem:** The graphic is present and its numbers match, but the whiskers represent the 10th and 90th percentiles, not the full range or the usual boxplot outlier rule. A nonspecialist could mistake the endpoints for the smallest and largest organizations. Unequal dollar intervals on the logarithmic axis also need explanation. The joined word is a surviving insertion-spacing artifact.

**Evidence:** `profile-charts.R`, boxplot construction, maps `xmin = p10`, `xlower = p25`, `xmiddle = median`, `xupper = p75`, `xmax = p90` and uses `scale_x_log10`. The embedded replacement image has four median labels and filer counts that agree with the saved percentile table; the superseded chart is deleted.

**Confidence:** Certain.

**Smallest fix:** Separate “boxplot shows” and add: “Boxes show the middle half of positive-spending filers, the line marks the median, whiskers span the 10th to 90th percentiles, and equal horizontal distances represent equal spending ratios.”

## Figures checked that match

Numeric agreement below does not remove the population or interpretation qualifications above. All surviving table headings and row-to-value assignments were checked; the switched Funders and Grants columns are correctly aligned.

| Location | Matching figures checked | Evidence |
|---|---|---|
| Opening form descriptions | Full 990: $200,000 receipts or $500,000 assets; EZ: below both; PF regardless of size | IRS form-selection table linked above; postcard qualification is finding 8 |
| First summary comparison | $632k / $485k / $453k; 19 peer metros and all 19 names | Targeted 2023 panel calculation: $632,254 / $484,696 / $452,600 |
| Coverage table, every cell | Registry totals 5,146 / 4,067 / 4,046 / 1,041; full 990 1,151 / 885 / 872 / 247; EZ 382 / 311 / 311 / 71; PF 307 / 2 / 2 / 0; unseen 3,306 / 2,869 / 2,861 / 723; all printed percentages | `output/chart_a_coverage_ty2023.csv`, all corresponding rows |
| Coverage note | 722 of 2,869, about one in four (25.17%) | `output/chart_a1b_recognized_after_2023.csv`, public-charity row |
| Institution summary | 13, $10.7bn of $15.0bn, within the actual population | `output/profile-charts.txt`, A2: 13, $10.68bn and $4.36bn |
| Recognition summary/table/chart | 2014-2021 range 127-195, 159 in 2021; 248 / 266 / 324 / 347 in 2022-2025; total 2,432; chart category counts | Targeted sum of `output/chart_b_starts_by_ruling_year.csv`; “130-200” is approximate |
| Spending paragraph and replacement boxplot | $332k / $347k / $632k / $509k; 1,184 / 319 / 875 / 248 filers | `output/chart_d_expense_percentiles_ty2023.csv`, lines 3-6; all box/whisker endpoints match these rows |
| EZ spending paragraph | 309; about a quarter (26.1%); 0.5%; $24m of $4.41bn; $67k median | `output/chart_d2_ez_weight_ty2023.csv`: $23,527,888, combined $4,408,109,319, median $66,663 |
| Human-services table and reply | Total 1,041; all eight counts 467 / 159 / 145 / 100 / 60 / 47 / 34 / 29 and percentages 45 / 15 / 14 / 10 / 6 / 5 / 3 / 3 | Targeted registry grouping by NTEE first letter P / N / O / L / I / K / J / M; percentages sum to 101% because of rounding |
| Exit table and chart | 2016-2021; all six denominators and rates, including provisional 2021 rate; summary range 3-6% | `output/chart_c1c_exits_three_year.csv`, lines 2-7; three-year rule and through-2023 horizon match |
| Government-grant table/chart/summary | All 24 cells: Davidson all 17.7 / 16.9 / 16.4 / 15.5; peers all 18.2 / 16.5 / 17.8 / 18.5; rest all 16.4 / 16.5 / 16.4 / 14.8; Davidson HMS 17.9 / 14.5 / 14.2 / 15.7; peers HMS 28.0 / 20.3 / 21.1 / 21.6; rest HMS 26.2 / 26.0 / 26.5 / 23.8 | `output/chart_e_govt_grant_share_2020_2023.csv`, lines 2-25; each row/column label is correctly assigned |
| No-government-grants statements | 53% in 2020; 66% in 2023; about two in three | Recomputed complements of positive-reporting counts: 52.96296% and 65.72077%; peer/rest 2023 71.04472% / 66.97490% |
| Workforce table/chart/summary | 757 to 881 (+16%); $4.15bn to $4.39bn (+6%); 47,861 to 44,948 (-6%); 625 common filers; +9% real spending and -0.6% employment | `output/chart_f_filers_spending_employees.csv`, lines 2-6; `output/chart_f_balanced_sensitivity.csv`, line 3; direct common-filer check gives 42,496 to 42,231 employees and $3,764,785,587 to $4,089,143,390 |
| Author's spending reply | A few large organizations drive most of the net increase | Direct common-filer calculation: top three expense increases $164,807,906 of $324,357,803 net increase (50.81%); top five $216,756,220 (66.83%); does not verify the separate assertion about more goods/money reaching constituents |
| List matching and scope | 159 / 147 / 4 / 8; Davidson 136; comparison 123; exclusions 7 / 3 / 2 / 1 | `output/profile-list.txt`, match-outcome section; direct list/registry join confirms the scope decomposition |
| Ecosystem Map comparison, every numeric cell | 123 / 4,046; ages 23 / 11; newer 14% / 36%; full 990 96 / 872; spending $1.77m / $627k; employees 20 / 4; reporting grants 62% / 35%; revenue shares 17.2% / 15.6% | `output/list_profile_vs_davidson.csv`, lines 2-3; ages 22.8 / 11.1 and spending $1,768,752 / $627,396 round correctly |
| Human-services reply | 55 of the 123 mapped comparison charities; 1,041 human-services charities within 4,046 noninstitutional Davidson charities | Direct list/registry join using the comparison exclusions; all four named service-provider examples in the reply also have non-HMS codes (UNU, UNU, HEL, REL) |
| Top-ten funders table, every numeric and Yes/No cell | All ten ranks, counts, dollar amounts, rounded shares and map indicators match; total top-ten share 67% | Targeted five-year `amount_total` aggregation by funder; exact top-ten share 67.24050%; fifth row is 99.35% noncash, though the specific claim that it is food was not independently established |
| Annual grants table, every cell | Years 2019-2023; funders 130 / 170 / 172 / 170 / 167; grant rows 1,539 / 2,312 / 1,170 / 1,124 / 1,074; reached 96 / 103 / 103 / 104 / 118; totals $34.6m / $60.3m / $47.8m / $56.7m / $63.4m | Direct aggregation of `data/funders_to_listed_grants.csv`; `output/profile-funders.txt`, lines 8-20; headings correctly aligned |
| Funding narrative, summary and author replies | Five years; 247 distinct funders; 122 of 136 recipients; median nine funders; largest/top-three/top-ten shares 25% / 46% / 67%; yearly count range 130-172 | `output/profile-funders.txt`, lines 33-37 and 67-69; direct totals agree |
| Funders note and reply | 167, 115 private foundations, 77 below $25k, 13 at least $1m, within listed-recipient giving | Targeted 2023 funder aggregation; see finding 2 |
| Listed-to-listed grants | 24 funders; $21m in 2019 and $42m in 2023 | `output/profile-funders.txt`, lines 67 and 72-76: $20,974,608 / $41,568,843 |
| Companion spreadsheet counts/bands | 14 expense fallbacks to 2022; 134 figures; 50 Small / 56 Medium / 28 Large; 25 without a figure; boundaries under $1m, $1m to under $10m, at least $10m; 35 grant-itemizing funders versus 24 in the earlier scope | `output/profile-list.txt`, lines 152-159; `output/profile-size.txt`, lines 1-25; `profile-size.R` band definitions; `output/profile-davidson-grants.txt` grant inventory |
| Non-Davidson funder note and replies | 2020 $631k; 2023 $978k and 25 grants, about two-thirds; 2024 $701k Davidson and $1.46m total | `output/boedecker_grants_davidson.csv`, lines 2, 5-6: $630,864 / $978,357 / $701,000; 2023 share 65.0%; region-file sum gives 2024 total $1,462,970, not Davidson giving |
| Research citation | 2025, volume 36, pages 57-69 | [Publisher record](https://onlinelibrary.wiley.com/doi/10.1002/nml.21650); exact operational-method attribution was not independently confirmed |

## Could not verify, or could verify only in part

- **Individual revocations and reinstatements:** The eight cases, seven restorations, five retroactive restorations, their stated years (2010, 2015, 2018, 2021), the May 2016/May 2017 gap, and May 2020/March 2021 sequence are repeated in existing narrative material, but the supplied data/output files do not include the underlying IRS revocation-history extract or determination letters. Repetition is not independent verification. The remaining organization's last BMF appearance in 2010 does not by itself prove “no IRS record since.” Original revocation and determination records would settle these claims. No organization names are reproduced here.
- **Next release timing and completeness:** “We can expect more data at the end of 2026 for tax year 2024” has no supplied release announcement. The [IRS release schedule](https://www.irs.gov/statistics/soi-tax-stats-upcoming-data-releases) does not establish that promised tax-year coverage for the NCCS product. The local analysis already read a partial 2024 CORE release. “Latest complete year” should mean the analysis cutoff, not a guarantee that every 2023 return has arrived. A producer release plan or announcement would settle the date; otherwise the smallest fix is to remove the forecast.
- **Vintage label:** The supplied analysis describes September 2026 BMF and saved registry counts agree, but this review did not retrieve upstream source manifests to independently authenticate that vintage. The saved list-analysis log identifies a rolling BMF read dated 2026-11-09. The upstream manifest would settle the exact source-vintage label.
- **Peer selection:** The 19 named metros match the data group, but the supplied files do not establish a population-size criterion for “similar size”; that description needs the original selection rule.
- **Why spending rose:** The concentration of the increase is verified above. Total expenses alone do not prove that more money or goods reached constituents; a decomposition of grants, program expenses and other costs would be needed for that part of the author's reply.
- **Why observed 2019 funding was lower, and the COVID explanation:** See findings 6-7. Reporting rules and grant totals do not identify causal contributions.
- **“Mostly donated food” under the top-ten table:** The fifth row is overwhelmingly noncash ($9,497,838 of $9,560,226). The local matched-grant purpose field does not identify the noncash goods as food. The original Schedule I noncash description would verify that last step.
- **Prior hand checking, match quality and senior review:** Saved outputs establish match counts and say name pairs were written for hand checking. They do not independently establish that every ambiguous match was resolved correctly or authenticate the claimed prior senior-researcher review. Those are process claims requiring the original review record. This was a document-to-data check, not a new audit of every original tax return or identity match.
- **Research method:** The publisher record and abstract support the citation and the general importance of missed filings and postcard coverage. The accessible record did not expose the full methods, so attribution of this exact three-year operational rule remains unverified.

## Reproducing the targeted calculations

Run the following in R from `requests/2026-10-nashville-msa`. These commands read selected local columns and saved tables only. They do not source the full scripts, access S3 or print stakeholder names. Commands used during review were run with `Rscript` against temporary scripts containing these equivalent operations.

```r
library(arrow)
library(dplyr)

# Positive-spending full-990 e-file comparison, with the two supplements removed.
supplement <- c("620485733", "061395640")
p <- open_dataset("data/panel_charities.parquet") |>
  filter(tax_year == 2023L, exp_total > 0, !(ein9 %in% supplement)) |>
  select(ein9, grp, geo_county_fips, exp_total) |>
  collect() |>
  mutate(group = case_when(
    grp == "Nashville" & geo_county_fips == "47037" ~ "Davidson",
    grp == "Peer metros" ~ "Peers",
    grp == "Rest of US" ~ "Rest",
    TRUE ~ NA_character_
  ))
p |>
  filter(!is.na(group)) |>
  group_by(group) |>
  summarise(n = n(), median = median(exp_total))
# Davidson: 877, 632254; Peers: 29271, 484696; Rest: 207927, 452600.

u <- open_dataset("data/universe_tn.parquet") |>
  filter(geo_county_fips == "47037", subsection_code == "3",
         !(foundation_code %in% c("2", "3", "4")),
         last_year_in_bmf >= 2026L, nteev2_subsector == "HMS") |>
  select(ntee_code_clean) |>
  collect()
u |>
  count(letter = substr(ntee_code_clean, 1, 1)) |>
  mutate(pct = round(100 * n / sum(n)))
# I 60/6%; J 34/3%; K 47/5%; L 100/10%; M 29/3%;
# N 159/15%; O 145/14%; P 467/45%.

f <- read.csv("data/funders_to_listed_grants.csv",
              colClasses = c(funder_ein9 = "character"))
a <- f |>
  group_by(funder_ein9) |>
  summarise(total = sum(amount_total),
            recipients = n_distinct(recipient_row_id),
            listed = any(funder_is_listed)) |>
  arrange(desc(total)) |>
  mutate(rank = row_number(), share = 100 * total / sum(total))
a |> select(-funder_ein9) |> head(10)
# Amounts: 65402480, 28910058, 25941765, 12783466, 9560226,
# 8346401, 8090037, 6535113, 5786300, 5464718.
# Recipients: 83, 95, 59, 7, 18, 3, 50, 19, 47, 15.
# Map flags: TRUE TRUE TRUE FALSE TRUE TRUE TRUE FALSE TRUE FALSE.
# Shares round to 25, 11, 10, 5, 4, 3, 3, 2, 2, 2 percent.
f |>
  filter(tax_year == 2023) |>
  group_by(funder_ein9) |>
  summarise(total = sum(amount_total),
            pf = any(funder_is_private_foundation)) |>
  summarise(funders = n(), pf = sum(pf),
            under_25000 = sum(total < 25000),
            at_least_1m = sum(total >= 1e6))
# 167, 115, 77, 13.
f |>
  group_by(tax_year) |>
  summarise(grants = n(), funders = n_distinct(funder_ein9),
            reached = n_distinct(recipient_row_id), total = sum(amount_total))
# Exact dollar totals: 34646936, 60338015, 47836575, 56743205, 63402615.

g <- read.csv("output/chart_e_govt_grant_share_2020_2023.csv")
g |>
  filter(tax_year %in% c(2020, 2023)) |>
  mutate(no_grants_pct = 100 * (1 - filers_reporting_1e / filers)) |>
  select(population, group, tax_year, no_grants_pct)

r <- read.csv("output/chart_b_starts_by_ruling_year.csv")
r |>
  filter(ruling_year >= 2014, ruling_year <= 2025) |>
  group_by(ruling_year) |>
  summarise(total = sum(n))
# 195, 157, 131, 132, 127, 184, 162, 159, 248, 266, 324, 347.

read.csv("output/boedecker_grants_davidson.csv")
read.csv("output/boedecker_grants_by_region.csv") |>
  group_by(tax_year) |>
  summarise(total = sum(dollars))
# Total giving: 2423353, 1577667, 1683083, 1504668, 1462970.
```
