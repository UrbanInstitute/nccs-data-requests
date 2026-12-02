# Davidson County profile review, December 2, 2026

The document is close, but I would make the changes below before returning it. The new registry percentages, six geographical median comparisons, and recognition ratios reproduce at the printed precision. The housing comparison mixes two filer populations and describes a revenue share as an amount of money. Several summary statements still overstate what missing returns or annual filing rates establish. Please also explain the median and boxplot, and qualify “unchanged” employment. The eight-type spending table remains independently unverified: the local files contain the full-990 panel but not the CORE financial returns needed to reconstruct its combined 990/990-EZ population. That is an evidence gap to resolve before treating that table and its interpretation as checked.

## 2. Numerical checks

I read a temporary copy of the Word file, treating insertions as accepted and deletions as removed. I excluded the 11 deleted table rows and deleted pictures, inspected the five surviving embedded charts, and read the 60 comment records. Locations below use headings and paragraph openings rather than page numbers. The source Word file's SHA-256 was `ceb23fe70db3c1a5260da03063230d70ec6eb5c9c7c5a559d56c54e35ebe4d7b`.

All computations ran in memory using R, Arrow and dplyr. No analysis script was sourced or run, no read helper was called, and `_pins.csv` was not written. “Match” means numerical agreement at the document's precision, subject to the population qualifications below. Confidence in completed local calculations is high. “Unverified” is not a match or a finding that the printed number is wrong.

### Files and filters

- **R1, registered human services:** `data/universe_tn.parquet`, county FIPS `47037`, and `data/universe_peers.parquet`, `metro != "Nashville"`. In each, require `last_year_in_bmf >= 2026`, subsection 3, foundation code outside `2/3/4`, subsector `HMS`; exclude `HOS/UNI` and the two supplemental university identifiers in `profile-charts.R`. Group by the first letter of `ntee_code_clean`: P general human services, N recreation, O youth, L housing, I crime/legal, K food, J employment, M public safety. Divide by all HMS charities in the same geographical group. The peer denominator is pooled organizations, not an average of 19 metro percentages. Registry identifiers are unique.
- **R2, recognitions:** the same two registry files and geographical filters, `last_year_in_bmf >= 2026`, recognition year from `ruling_date`. Following section B of the script, count **all exempt organizations**, including private foundations and other exempt types. Divide the 2025 count by the sum of 2014 through 2021 counts divided by eight. This differs deliberately from the public-charity filter used for the other analyses.
- **P1, positive-spending full-990 comparisons:** `data/panel_charities.parquet`, tax year 2023, positive `exp_total`, both supplemental universities excluded. Davidson is `grp == "Nashville" & geo_county_fips == "47037"`; peers are `grp == "Peer metros"`; the other group is `grp == "Rest of US"`. The file already excludes HOS/UNI. I checked that 2023 records have one row per organization. I calculated both the script's panel population and a strict public-charity population excluding foundation codes 2, 3 and 4, because the panel still contains some such records.
- **P2, housing:** P1 joined by organization identifier to `ntee_code_clean` in the registry, selecting HMS and initial L. For grants, read `data/government_grants.parquet`, select full Form 990 and 2023, sort descending `filing_receipt_id`, retain one return per organization/year, and replace missing grants with zero, as in section E. Divide summed grants by summed revenue. I calculated results both with and without the positive-spending restriction.
- **C1, combined forms:** section D requires the union of CORE 990/990-EZ and the e-file panel, header-based tax-year dating with the script's fallback, removal of CORE duplicates of e-file filings, full 990 preferred to EZ, and one organization/year. Then select 2023, public charities, no hospitals/universities, and positive expenses. The local `data/` directory has no CORE financial-return extract. Its cached header files identify years but contain no expenses. Consequently C1 cannot be reconstructed from these local records. Earlier review aggregates are not a substitute for the underlying returns.

### Recomputed figures and unresolved attempts

For the first eight rows, the document and review entries are **Davidson count; Davidson percentage; peer percentage**. Exact peer counts are included to make the denominator auditable.

| Where | Document's figure | My figure | Result and source |
|---|---|---|---|
| Type table, general human services | 467; 45%; 43% | 467; 44.8607%; 23,963/55,747 = 42.9853% | Match, R1 |
| Type table, recreation and sports | 159; 15%; 21% | 159; 15.2738%; 11,570/55,747 = 20.7545% | Match, R1 |
| Type table, youth development | 145; 14%; 15% | 145; 13.9289%; 8,562/55,747 = 15.3587% | Match, R1 |
| Type table, housing and shelter; following sentence | 100; 10%; 7% | 100; 9.6061%; 4,092/55,747 = 7.3403% | Match, R1 |
| Type table, crime and legal services | 60; 6%; 4% | 60; 5.7637%; 2,153/55,747 = 3.8621% | Match, R1 |
| Type table, food and nutrition | 47; 5%; 4% | 47; 4.5149%; 2,332/55,747 = 4.1832% | Match, R1 |
| Type table, employment | 34; 3%; 2% | 34; 3.2661%; 1,237/55,747 = 2.2190% | Match, R1 |
| Type table, public safety and disaster relief | 29; 3%; 3% | 29; 2.7858%; 1,838/55,747 = 3.2970% | Match, R1 |
| Type table total; new takeaway's “a quarter” | 1,041 of 4,046 | 1,041/4,046 = 25.7291% | Match as an approximation. Current noninstitutional public charities, R1 before restricting to HMS for the denominator |
| Spending table, general human services | 152 filers; $421,000 median; $555.0M total | C1 unavailable. Full-990-only subset: 121; $655,524; $552,944,855 | Unverified combined-form figures; subset is not a like-for-like disagreement |
| Spending table, recreation and sports | 35; $198,000; $36.7M | C1 unavailable. Full-990-only subset: 23; $343,166; $36,091,478 | Unverified, C1; subset from P1 plus N code |
| Spending table, youth development | 35; $251,000; $39.8M | C1 unavailable. Full-990-only subset: 25; $367,877; $39,279,840 | Unverified, C1; subset from P1 plus O code |
| Spending table, housing and shelter | 37; $321,000; $78.4M | C1 unavailable. Full-990-only subset: 33; $348,816; $78,016,555 | Unverified, C1; subset from P2 |
| Spending table, crime and legal services | 27; $485,000; $34.6M | C1 unavailable. Full-990-only subset: 24; $625,594; $34,273,934 | Unverified, C1; subset from P1 plus I code |
| Spending table, food and nutrition | 10; $257,000; $153.6M | C1 unavailable. Full-990-only subset: 6; $669,360; $153,316,452 | Unverified, C1; subset from P1 plus K code |
| Spending table, employment; next paragraph | 10; $1.36M; $216.8M | C1 unavailable. Full-990-only subset: 9; $1,931,181; $216,716,811 | Unverified, C1; subset from P1 plus J code |
| Spending table, public safety and disaster relief | 13; $125,000; $3.7M | C1 unavailable. Full-990-only subset: 7; $334,071; $3,253,539 | Unverified, C1; subset from P1 plus M code |
| Spending table total | 319; $347,000; $1.12B | Printed row counts sum to 319; rounded row totals sum to $1.1186B, which rounds to $1.12B. Overall median cannot be derived from group medians | Internal arithmetic agrees; original-record C1 verification remains unavailable. Saved percentile table corroborates 319 and $347,270 only |
| First paragraph below spending table | Seven of eight medians under $500,000; exception $1.36M with 10 filers | Seven of the eight **printed** medians are below $500,000 | Internal consistency only; the eight underlying medians and 10-filer count remain unverified |
| Third paragraph below spending table | Food, employment and public safety each have 13 or fewer filers | Printed counts are 10, 10, 13 | Internal consistency only; underlying combined-form counts remain unverified |
| “Most organizations are small,” all charities: Davidson / peers / other US | $632,000 / $485,000 / $453,000 | Script population: $632,254 / $484,696 / $452,600; positive-spending n = 877 / 29,271 / 207,927 | Match, P1. Same figures recur in the first takeaway |
| Same comparison, strict public-charity check | Same three figures | $632,254 / $485,276 / $453,204; n = 875 / 29,245 / 207,713 | Match at printed precision, P1 with foundation codes 2/3/4 removed |
| Same paragraph, human services: Davidson / peers / other US | $509,000 / $514,000 / $466,000 | Script population: $509,094 / $513,789.50 / $466,181; n = 248 / 9,102 / 64,147 | Match, P1 and `focus == "HMS"` |
| Same HMS comparison, strict public-charity check | Same three figures | $509,094 / $514,344 / $466,448; n = 248 / 9,097 / 64,104 | Match at printed precision, strict P1 |
| Housing paragraph, median spending | $349,000 Davidson; $524,000 peers | Positive spending: $348,816 among 33; $524,075 among 1,439 | Match, P2, but not the paragraph's stated 34-person population |
| Housing paragraph, “only 34 Davidson organizations” | 34 | 34 full-990 records, including one with zero spending; only 33 enter the quoted median | Count matches the unrestricted population; mixed denominators, P2 |
| Housing comparison, alternative including zero spending | $349,000 / $524,000 | $348,043 / $506,849.50 among 34 / 1,464 | Mismatch under this alternative population. This explains the discrepancy; it is not an alternative estimate of the positive-spending median |
| Housing paragraph, grants as share of revenue | 7% Davidson; 28% peers | All matched full-990 housing filers: $6,004,173/$90,417,671 = 6.6405% (34); $1,596,495,584/$5,736,920,930 = 27.8284% (1,464) | Match, P2 |
| Housing grants, positive-spending sensitivity | Same rounded percentages | 6.6106% (33 Davidson filers); 27.8277% (1,439 peer filers) | Same rounded result, P2, positive spending |
| Recognition ratios, Key Takeaways and “New organizations” | 2.2 Davidson; 2.3 peers | 347 / (1,247/8) = 2.22614; 17,768 / (61,349/8) = 2.31697 | Match, R2, pooled all-exempt counts |
| Recognition ratio, public-charity sensitivity | No separate charity-only figure printed | Excluding foundations and hospitals/universities: 308/135 = 2.28148 Davidson; 15,919/6,637.875 = 2.39821 peers | Different population gives 2.3 and 2.4. Use R2 for the document's all-nonprofit recognition claim |
| Recognition table, annual counts and total | 127–195 in 2014–2021; 159 in 2021; 248, 266, 324, 347 in 2022–2025; total 2,432 | 2014–2025: 195, 157, 131, 132, 127, 184, 162, 159, 248, 266, 324, 347; sum 2,432 | Match, R2; “130 to 200” is approximate |
| Recognition chart, title's doubling claim | More than doubled, 2021 to 2025 | 347/159 = 2.18239 | Match, R2 and saved recognition table |
| Reworded employee takeaway and workforce paragraph | 625 common filers; spending +9%; employees “unchanged” / “flat” | 625; spending $3,764,785,587 to $4,089,143,390 = +8.6156%; employees 42,496 to 42,231 = -0.6236% | Spending matches rounding; “unchanged” is too exact. `panel_charities.parquet`, Davidson, supplemental exclusions, same identifiers in 2019 and 2023, sum `exp_total * deflator` and employees |

### Other figures in changed passages, checked against saved output

These are saved-output checks, not a claim to have reconstructed the combined-form inputs.

| Where | Document's figure | Saved figure / calculation | Result and file |
|---|---|---|---|
| Takeaway on full returns | 4,046 public charities; 872 full returns; about one in five | 4,046; 872; 21.55% | Match, `output/chart_a_coverage_ty2023.csv`, public charities excluding institutions |
| New HMS takeaway | 1,041 registered; 247 full returns; $347,000 median | 1,041; 247 in coverage; 319 positive-spending combined-form filers, median $347,270 in expense table | Numbers match, but “every organization that filed a return” overstates coverage. `chart_a_coverage_ty2023.csv` and `chart_d_expense_percentiles_ty2023.csv` |
| Small-organizations paragraph and boxplot | $332,000 / $347,000 / $632,000 / $509,000; chart n 1,184 / 319 / 875 / 248 | $331,787 / $347,270 / $632,254 / $509,094; same four n | Match, `output/chart_d_expense_percentiles_ty2023.csv` |
| EZ paragraph | 309; about a quarter; 0.5%; $24M of $4.41B; $67,000 median | 309; 26.1%; 0.5%; $23,527,888 of $4,408,109,319; $66,663 | Match, `output/chart_d2_ez_weight_ty2023.csv`; these are expenses, not money “held” |
| Stopped-filing takeaway, section and chart | 3–6%; 2016–2021 | 5.5, 3.7, 3.9, 3.3, 3.4, 5.3%; prior-filer denominators 1,559, 1,555, 1,575, 1,608, 1,626, 1,614 | Match, `output/chart_c1c_exits_three_year.csv`; closure and consistency claims need qualification |
| Government-grant takeaway | 15.7%, 21.6%, 23.8% in 2023 | Same HMS aggregate shares | Match, `output/chart_e_govt_grant_share_2020_2023.csv` |
| Government-grant takeaway and section | About two in three / 66% Davidson in 2023; 53% in 2020 | No positive grants: 65.7208% and 52.9630%; 2023 peers 71.0447%, other US 66.9749% | Match as rounded descriptions, same saved grants table, all-charity rows, `1 - filers_reporting_1e/filers` |
| Workforce table and chart | 757 to 881 (+16%); $4.15B to $4.39B (+6%); 47,861 to 44,948 (-6%) | +16.3804%; +5.7881%; -6.0864% | Match, `output/chart_f_filers_spending_employees.csv` |
| Workforce common-filer column and takeaway | 625; +9% spending; -0.6% employees | 625; +8.6%; -0.6% | Match, `output/chart_f_balanced_sensitivity.csv`, 2023 endpoint |

## 3. Findings, in priority order

### 1. Resolve the combined-form table's evidence gap before calling it verified

**Passage:** “The table below breaks down spending by type:” and the table headed “Filed a 990/990-EZ for tax year 2023.”

**What to change and why:** The eight rows are plausible, their counts add to 319, and their rounded spending totals add to the printed $1.12 billion. However, the underlying combined-form figures cannot be independently reproduced from the supplied local files. The full-990-only results above are different populations and must not be used to label these rows erroneous or correct. In particular, neither the employment median nor the seven-of-eight conclusion has passed an original-record check.

**Evidence and confidence:** High confidence about the missing local input. `profile-charts.R` obtains CORE returns through `read_core()` rather than a saved `data/` financial extract. `data/efile_v2_1-cache/` contains header dates and form types only. The full-990 panel cannot supply EZ expenses or reproduce the script's CORE/e-file union. Confidence in the table's actual values remains undetermined.

**Suggested wording:** Add a verified population note once the check is completed: “Organizations with an observed full Form 990 or 990-EZ for tax year 2023 and positive reported spending; hospitals and universities excluded.” Please obtain a read-only copy of the pinned CORE inputs and reproduce the eight rows before retaining the associated conclusions as checked. This is a review limitation, not a request to change a number without evidence.

### 2. The housing paragraph combines different denominators and overstates what the grant comparison measures

**Exact passage:** “Among organizations that file the full Form 990, Davidson's housing and shelter organizations are smaller than those in similar metros (median spending of $349,000 against $524,000) and report less government grant money (7 percent of revenue against 28 percent). This comparison rests on only 34 Davidson organizations, and might not reflect all charities of this type.”

**What to change and why:** The medians use 33 positive-spending Davidson organizations and 1,439 peers. The grant shares use 34 and 1,464, respectively. One Davidson filer has zero spending. Keeping all 34 for the median gives $348,043, compared with $506,849.50 among all 1,464 peer filers. Neither approach is inherently an arithmetic error, but the text needs to say which it uses. Also, a lower percentage of revenue does not establish fewer grant dollars per organization. The small-number caution is helpful; keep it.

**Evidence and confidence:** High, P2. Both calculations are shown in the numerical table. The grant result is a ratio of sums, not the typical organization's grant share.

**Suggested wording, preserving the positive-spending convention elsewhere:** “Among full Form 990 filers reporting positive spending in 2023, median spending for housing and shelter charities was $349,000 in Davidson (33 organizations), compared with $524,000 in the comparison metros (1,439 organizations). In the full filing groups, government grants made up 7 percent of combined revenue for 34 Davidson organizations and 28 percent for 1,464 organizations in the comparison metros. These results describe the observed filers, rather than all housing and shelter charities.”

### 3. Missing full returns still do not establish that most registered charities are small

**Exact passage, Key Takeaways:** “Because the full Form 990 is only required to be filed by larger organizations with gross receipts normally of $200,000 or more, or total assets of $500,000 or more, this tells us that most public charities in Nashville are small although some might be new and have not filed a return or are filing returns late.”

**What to change and why:** The new qualification helps, but the conclusion still assigns a size to organizations without financial data. Coverage shows 872 full-990 returns among 4,046 currently registered noninstitutional public charities and 2,861 with no financial return seen. It cannot separate small organizations from missing returns, later recognitions and other explanations. This part of November 23 finding 1 remains unfixed; the improved coverage paragraph and comment reply no longer make the older errors.

**Evidence and confidence:** High, saved coverage and recognized-after-2023 tables. Full-990 filing is also a choice available to some smaller organizations, as the [IRS form-selection table](https://www.irs.gov/charities-non-profits/form-990-series-which-forms-do-exempt-organizations-file) explains.

**Suggested wording:** “About one in five of Davidson's 4,046 registered public charities outside hospitals and universities had a full Form 990 observed for 2023. Many observed financial-return filers were small, but the data do not establish the size of charities with no financial return seen.” Consider “Spending among organizations with financial returns” for the section now headed “Most organizations are small.”

### 4. Recognition counts need their survivor qualification in the takeaway, and “each year” is too broad

**Exact passages:** “More new nonprofits are being recognized each year in Davidson.” Also: “The counts also cover only organizations still in the BMF today, so earlier years are undercounted and the true rise is less steep.”

**What to change and why:** The 2.2 and 2.3 ratios are correct for all exempt organizations still registered in 2026. They are not charity-only ratios, historical counts of all recognitions, or counts of openings. Earlier annual totals fluctuate. The current file also cannot establish the size or direction of the difference from the true historical trend: it omits organizations no longer registered in later cohorts as well as earlier ones. The chart's survivor subtitle is helpful. This is the remaining part of November 23 finding 4.

**Evidence and confidence:** High about the observed counts and limits, R2. The 2014–2021 average is 155.875 in Davidson and 7,668.625 across the 19 pooled metros. The chart's separate 2021-to-2025 doubling claim is supported by 159 and 347; it uses a different baseline from the 2.2-times-average calculation, without contradicting it.

**Suggested takeaway:** “Among nonprofits still registered in 2026, recognition counts rose each year from 2022 to 2025. The 2025 count was 2.2 times the 2014–2021 annual average in Davidson and 2.3 times that average across the 19 comparison metros.”

**Suggested caveat:** “These counts omit organizations no longer on the registry and measure IRS recognition rather than the year operations began. They cannot establish the full historical trend.” Use “about 130 to 200” or the exact 127 to 195 range consistently.

### 5. The filing summary still implies continuous filing and a sector-wide closure bound

**Exact passages:** “Most organizations consistently filed tax returns.” “These figures are an upper limit on closures, for two reasons:” Chart legend: “Final.”

**What to change and why:** The six annual prolonged-nonfiling rates do not establish that most registered organizations filed continuously. Each denominator consists of the previous year's observed 990/990-EZ filers, excluding private foundations; postcard-only organizations and organizations never seen filing are outside it. Nor do the figures bound closures throughout the sector. “Final” is too categorical when the operational rule includes “none since” and future returns can alter that assessment. The light 2021 bar appropriately signals its shorter follow-up, but earlier years are not immutable. November 23 finding 12 remains unresolved.

**Evidence and confidence:** High. `output/chart_c1c_exits_three_year.csv` supports every rate and the chart's 3–6 percent claim. The script evaluates subsequent filings through tax year 2023, with more follow-up for the earlier cohorts.

**Suggested wording:** “Between 3 and 6 percent of prior-year full Form 990 or 990-EZ filers met the prolonged-nonfiling rule in each year from 2016 to 2021. These are possible closures among observed filers, not confirmed closures or a rate for all registered organizations.” Replace “Final” with “Later years also checked,” and add “using returns through 2023.”

### 6. Keep the new human services takeaway within its actual filing population

**Exact passage:** “Counting every organization that filed a return, their median spending is $347,000, about the same as other charities.”

**What to change and why:** This is the median among observed 990/990-EZ filers with positive spending, not every organization filing any return. Postcards are absent. The $332,000 benchmark is all noninstitutional charities, including human services, rather than the complementary group of “other charities.” The detailed paragraph has the same issue when it opens with “Human services organizations are about the same size as other Davidson charities.”

**Evidence and confidence:** High about the saved-output population and labels: `output/chart_d_expense_percentiles_ty2023.csv` has 319 HMS filers at $347,270 and 1,184 all-charity filers at $331,787. Independent reconstruction of the combined-form figures remains limited as described above.

**Suggested wording:** “Among observed full Form 990 and 990-EZ filers with positive spending in 2023, median spending was $347,000 for human services charities, close to the $332,000 median for all Davidson charities in this group.”

### 7. Use “nearly unchanged” employees, and distinguish the workforce chart's population

**Exact passage:** “Among the same organizations, between 2019 and 2023, spending rose 9 percent after inflation and the number of reported employees remained unchanged.”

**What to change and why:** Employees decreased by 265, or 0.6236 percent, among the 625 common filers. “Flat” is a reasonable approximation; “remained unchanged” is an exact claim that conflicts with the table's -0.6 percent. The workforce chart shows all observed filers in each year, so its -6 percent label does not contradict the near-flat common-filer result. Keep that distinction explicit near the chart.

**Evidence and confidence:** High, independent panel calculation and both saved workforce tables. Spending increased 8.6156 percent in the common-filer group, supporting the rounded 9 percent.

**Suggested wording:** “Among the 625 organizations observed in both 2019 and 2023, spending rose 9 percent after inflation and reported employee totals were nearly unchanged, falling 0.6 percent.” Add beside the chart: “The chart includes a different set of filers in each year; the final table column compares only organizations observed in both years.”

### 8. Make the geographical and organizational comparison labels accurate and consistent

**Exact passages:** “$453,000 nationally.” “Their $632,000 median compares with $485,000 in similar metros and $453,000 in the rest of the country.”

**What to change and why:** “Nationally” still suggests a national median. The saved `Rest of US` group is a narrower comparison: `analysis-round1.R` separates the Nashville metro, the 19 peer metros and the rest of Tennessee before assigning this group. It therefore is not literally every organization outside Davidson and the 19 metros. “Comparison metros,” “similar metros” and “peer metros” also alternate. The local records verify the membership of the 19 metros, but not a criterion establishing their similarity. The earlier national-label issue remains partly unresolved.

**Evidence and confidence:** High about the code and group membership; similarity of the metros is unverified. There is also a population implementation issue: the 2023 panel contains 2 Davidson, 27 peer and 229 other-US records classified as private foundations. The script excludes these codes from its registry definition of public charity but does not remove them from its panel. The strict checks above leave all six printed medians unchanged at their displayed precision. They do not establish that every other panel result would be unchanged.

**Suggested wording:** Use “19 comparison metros” and “other US comparison areas” throughout, including chart labels. Add a short methods note: “The other US group excludes the Nashville metro, the 19 comparison metros and the remainder of Tennessee.” For spending, specify “full Form 990 filers with positive spending in 2023.” Align the public-charity exclusion across the calculations before describing every panel result as a public-charity result.

The existing counts note explains part of the 872-versus-881 difference, but not the positive-expense filter or the small foundation-status difference. Suggested expansion: “The registry tables count organizations still registered in 2026. The annual filing panels can include organizations no longer registered, and the spending medians exclude zero or missing expenses, so their counts differ.” This is the remaining methods clarification from November 23 finding 3.

### 9. Explain the boxplot and median, and revise the small-group warning

**Exact passages:** “The lines run from the lowest tenth to the highest tenth of organizations.” “In these groups, one organization can have a disproportionate effect on the median.” Chart title: “Davidson County charities: total spending, tax year 2023.”

**What to change and why:** The new explanation of the lines helps, but the boxes, median and uneven dollar spacing are still unexplained. The axis uses a logarithmic scale. A median is based on the middle observations, so a single very large spender does not pull it upward as it would an average. With 10–13 filers, including or excluding records can change which observations occupy the middle, but the data supplied do not demonstrate a disproportionate effect. Please describe limited coverage without implying that the median is driven by an extreme value. The title accurately names the measure, but it is a topic title rather than a finding, unlike the other four charts.

**Evidence and confidence:** High about the chart construction: section D maps whiskers to the 10th and 90th percentiles, boxes to the 25th and 75th, the internal mark to the median, and uses `scale_x_log10`. The saved endpoints agree visually with the four plotted boxes. The exact combined-form small-group counts remain independently unverified.

**Suggested wording:** “The median is the middle spending amount: half the organizations spent less and half spent more. Each box contains the middle half of filers, and the lines extend from the 10th to the 90th percentile. Equal distances across the chart represent equal spending ratios.” For the warning: “Only 10 to 13 filers are shown in each of these three groups. Their medians describe those observed filers and may change if additional returns become available.” Once the combined-form data check is complete, a finding title could be “Median spending was $332,000 among Davidson charity filers,” retaining the form, positive-spending and exclusion notes.

### 10. Replace unexplained terms and a misleading description of spending

**Exact passages:** “The 309 organizations that file the shorter 990-EZ are about a quarter of these filers but hold 0.5 percent of the money: $24 million of $4.41 billion in spending.” “Public charities.” “Gross receipts.” “2019 = 100.”

**What to change and why:** Expenses measure money spent, not money held. “Public charity” is central to both new tables but is never defined in the accepted body; its explanation exists only in a comment. “Gross receipts” and the workforce chart's index notation also need brief explanations for these readers. Use “human services charities” consistently for the classified public-charity subset, and use “public safety and disaster relief” rather than shortening the type to “public safety” in the final paragraph.

**Evidence and confidence:** High, accepted text, saved EZ expense totals, and chart labels. The general human services category has no examples explaining what it includes; examples should come from the classification documentation rather than be guessed.

**Suggested wording:** “The 309 shorter-form filers were about a quarter of the observed filers but accounted for only 0.5 percent of their combined spending: about $24 million of $4.41 billion.” Define public charities on first use as “tax-exempt charitable organizations other than private foundations”; explain gross receipts as money received before expenses are deducted. Explain the index: “Each measure starts at 100 in 2019; 110 means it is 10 percent higher than in 2019.”

### 11. Two short surviving statements elsewhere still need correction

**Exact passage, Data Limitations:** “Organizations under $50,000 in receipts file no financial information. They are counted in the BMF and nowhere else.”

**Evidence, problem and confidence:** High. The revised opening now correctly says eligible small organizations **can** file a postcard, but this later absolute statement remains inconsistent with it. Some eligible organizations choose a financial return and can therefore enter the financial figures. The boundary is normally $50,000 or less. See the [IRS form-selection table](https://www.irs.gov/charities-non-profits/form-990-series-which-forms-do-exempt-organizations-file). This is the unresolved portion of November 23 finding 8.

**Suggested wording:** “Postcard filings contain no financial figures. Organizations that submit only postcards appear in registry counts but not in this profile's financial comparisons.”

**Exact passage, companion spreadsheet:** “A recipient is counted as a Davidson recipient by where it is based, not by where its recipients are located.”

**Evidence, problem and confidence:** High about the location rule in `profile-davidson-grants.R`; the final phrase names downstream grant recipients instead of people served. November 23 finding 14 is unchanged.

**Suggested wording:** “A grant recipient is counted as Davidson-based by its own location, not by where the people it serves live.”

### Chart-by-chart disposition

I opened all five `output/` images and the five surviving Word images. They show the same titles, plotted values and labels visually, although the PNG files are not byte-identical. Deleted predecessor images were excluded. The comparisons below use the saved tables, not a rerun of the plotting script.

| Chart title, quoted exactly except line wrapping | Check and disposition |
|---|---|
| “IRS recognitions in Davidson County more than doubled from 2021 to 2025” | Supported: 159 to 347. All 12 total labels and the four category series agree with `chart_b_starts_by_ruling_year.csv`. The survivor subtitle matters. This compares 2025 with 2021; the takeaway compares 2025 with the 2014–2021 average. Both are numerically supported, but clarify the broader historical claim as in finding 4. High confidence. |
| “Between 3 and 6 percent of Davidson filers stopped filing each year” | Supported within the stated 990/990-EZ population for the six displayed years. All six bar labels match `chart_c1c_exits_three_year.csv`. The title does not establish consistent filing by all organizations or confirmed closures. Revise “Final” as in finding 5. High confidence. |
| “Davidson County charities: total spending, tax year 2023” | Accurate topic label. Four n, medians and box/line endpoints agree with `chart_d_expense_percentiles_ty2023.csv`. No conflict with the saved spending paragraphs, but explain the visual and positive-spending population as in findings 6 and 9. It does not display the new geographical comparisons. High confidence in saved-table agreement; underlying combined-form data not independently reconstructed. |
| “Davidson human services charities get less of their revenue from government grants than those elsewhere” | Supported as a **combined revenue share** for observed full-990 HMS filers in each year 2020–2023. All 24 plotted annual shares and six endpoint labels match `chart_e_govt_grant_share_2020_2023.csv`. The all-charity panel need not show the same ranking because the title specifies human services. The nearby text explains that contracts and fees are excluded. Prefer “reported” and clarify the comparison groups as in finding 8. High confidence. |
| “From 2019 to 2023, more Davidson charities filed and spending rose” | Supported for the endpoints: filer index 116.4, real spending index 105.8; the reported-employee endpoint is 93.9. All five years of the three series match `chart_f_filers_spending_employees.csv`. The series do not rise every year, but the title does not claim that. No numerical conflict with the common-filer takeaway once “nearly unchanged” and the population distinction are stated. High confidence. |

## 4. What I could not check

- **The combined 990/990-EZ table and its three interpretive paragraphs:** All eight counts, medians and totals require the missing CORE financial-return records, including the information needed to apply the script's duplicate-removal rule. I checked internal addition and supplied full-990-only comparisons, but those do not verify the table. The overall saved percentile and EZ tables verify agreement with existing outputs only. No CORE source was downloaded and no pin-writing helper was invoked.
- **What makes the 19 metros “similar”:** The names match the 19 non-Nashville metros in `universe_peers.parquet`. A selection criterion establishing similarity was not supplied. The new percentages and ratios pool organizations across those metros; they do not describe the median metro.
- **Missing returns, actual closures, and historical recognition totals:** These records cannot establish the size or operating status of charities with no return seen, or reconstruct the recognition history of organizations absent from the current registry. The three-year stopped-filing rule is checked against the local script and saved results; its exact attribution to the research article was not independently re-audited.
- **Source vintage and forthcoming release:** The local files and analysis identify the registry as the 2026 source, but I did not retrieve an upstream manifest to authenticate the exact September label or a producer announcement supporting “we can expect more data at the end of 2026 for tax year 2024.” The latter remains unverified, not confirmed by its survival from the prior review. Remove the prediction or cite its source.
- **Individual status histories and other unchanged analyses:** I did not obtain the original revocation/reinstatement documents, recheck every organization identity, or audit the companion spreadsheet and grant-matching pipeline anew. The local records do not substantiate the surviving absolute claim that one listed organization has “no IRS record since” its revocation. Claims in comments about how increased spending reached constituents, family control of foundations, or the cause of earlier reporting differences should not be treated as verified by this review. The body has fixed several earlier scope problems, which are not repeated as findings here.
- **Word page layout:** This was a content/data review using accepted-view OOXML and visual inspection of the surviving chart images. I did not render a revised or accepted Word file, so I am not certifying pagination, table wrapping or chart legibility at final printed size.

Only this review file was created in the repository. The source Word document and its temporary copy were not edited; all scripts, local data, saved outputs and provenance files were left unchanged.
