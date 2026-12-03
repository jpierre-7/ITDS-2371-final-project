# Report plan: pages and visuals

Builds on `powerquery/Layoffs.pq` and `dax/measures.md`. Every visual from proposal section 6 is included; the checklist at the end maps each one to its page.
Canvas: 16:9 (default). One visual = one question. Title each visual with its finding, e.g. "Layoffs peaked in Q1 2023". Avoid plain labels like "Layoffs by Quarter".

## Rules for every page

- **Slicers:** Date (Between style, on `Date[Date]`), Region, Industry, Stage (on `Company Size Band`). Put them in one row across the top of every page, and keep them in sync with View → Sync slicers.
- **One color per entity, everywhere:** Region and Size Band keep the same colors on every page (table below). Single-series charts use slot 1 blue only.
- **No dual axis.** When two measures have different scales (employees laid off vs. layoff events, or layoffs vs. FRED rate), use two charts stacked with the same x-axis.
- **Labels:** turn data labels on only where they're needed (top bars, line endpoints, pie and doughnut slices). Turn axis gridlines off or set them to light gray.
- **Accessibility:** fill in alt text for each visual (Format → General → Alt text) with the finding in one sentence.
- **Caveat footer:** on every page, a text box reading "Totals are minimums: 35% of events have no headcount. Source: Layoffs.fyi via Kaggle."

### Colors

| Use | Colors |
|---|---|
| Single series (bars, lines, map bubbles) | `#2a78d6` blue |
| Region: North America, Asia, Europe, Latin America, Other | `#2a78d6`, `#eb6834`, `#1baf7a`, `#eda100`, `#898781` (gray for Other) |
| Size Band: Public, Growth, Acquired, Startup, Unknown | `#2a78d6`, `#eb6834`, `#1baf7a`, `#eda100`, `#898781` (gray for Unknown) |

These 4 hues pass the colorblind-separation check in this order. Gray is intentionally colorless, so "Other" and "Unknown" recede. Aqua and yellow are below 3:1 contrast on white, so pie and doughnut slices need visible data labels.
| Year as a series (2020 to 2025, ordered) | blue ramp light to dark: `#9ec5f4` `#6da7ec` `#3987e5` `#256abf` `#184f95` `#0d366b` |
| Heat map (magnitude) | blue gradient, min `#f0efec` to max `#104281` |
| Rolling average line | `#0b0b0b`, 2px, next to the blue monthly line |

---

## Page 1: Executive Summary

Answers: how big is this, at a glance?

```
[ Date ][ Region ][ Industry ][ Stage ]                        (slicers)
[ Employees laid off ][ Layoff events ][ Companies ][ Median % ][ Shutdowns ]
[ Monthly employees laid off, line + rolling avg (full width)                ]
[ Top 10 companies (bar) ]  [ Laid off by year (column) ]  [ % with count ]
caveat footer
```

| Visual | Fields | Notes |
|---|---|---|
| 5 KPI cards | Total Employees Laid Off, Layoff Events, Companies Affected, Median % Laid Off, Shutdowns | Card (new) visual, one row |
| Line (teaser) | X `Date[Year Month]`, Y Total Employees Laid Off + Rolling 3-Month Avg | Same visual as page 3, smaller |
| Bar | Y `company`, X Total Employees Laid Off, Top N = 10 | Sorted descending |
| Column | X `Date[Year]`, Y Total Employees Laid Off | Data labels on. Shows the 2023 peak |
| Card | % Events With Count | Label it "Events with a reported headcount" |

## Page 2: Where

Answers: where are the companies that cut jobs?

```
[ slicers ]
[ Point map, bubbles by city (2/3 width)       ][ Pie: share by region ]
[                                              ][ Bar: top 15 countries ]
caveat footer + "map shows company HQ, not where employees worked"
```

| Visual | Fields | Notes |
|---|---|---|
| Point map | Location `map_location`, Bubble size Total Employees Laid Off, Tooltips Layoff Events | Map visual: turn it on under File → Options → Security → "Use Map and Filled Map visuals". If Map isn't available, use the Azure Maps visual. Single blue |
| Pie | Legend `Region`, Values Total Employees Laid Off | 5 slices, region colors, labels show "category, % of total" |
| Bar | Y `country`, X Total Employees Laid Off, Top N = 15 | US will dwarf the rest. Put its value in a data label and keep a linear axis |

## Page 3: When

Answers: when were the waves, and has it slowed since 2023?

```
[ slicers ]
[ Monthly employees laid off + rolling 3-mo avg (line, full width)            ]
[ Monthly layoff events (line, full width, same x-axis)                       ]
[ Quarterly columns ][ Heat map: industry × quarter (matrix)                  ]
```

| Visual | Fields | Notes |
|---|---|---|
| Line | X `Date[Year Month]`, Y Total Employees Laid Off (blue) + Rolling 3-Month Avg (black) | Label the peak month and the last month only |
| Line | X `Date[Year Month]`, Y Layoff Events | Separate chart. The proposal's single combined chart would need a dual axis |
| Column | X `Date[Year Quarter]`, Y Total Employees Laid Off | Single blue |
| Heat map (matrix) | Rows `industry`, Columns `Date[Year Quarter]`, Values Total Employees Laid Off | Cell elements → Background color → gradient (colors above). Top N = 15 industries on rows, sorted by total. Turn off the totals row and column |
| Card or table (optional) | YoY Change % by `Date[Year]` | Answers "has it slowed": 2024 −42%, 2025 −20% |

## Page 4: Who

Answers: which industries, companies and stages?

```
[ slicers ]
[ Clustered columns: top 8 industries × year      ][ Doughnut: by size band ]
[ Decomposition tree (full width)                                            ]
```

| Visual | Fields | Notes |
|---|---|---|
| Clustered column | X `industry` (Top N = 8 by total), Legend `Date[Year]`, Y Total Employees Laid Off | Year colors use the ordered blue ramp, not 6 different hues |
| Doughnut | Legend `Company Size Band`, Values Total Employees Laid Off | 5 segments in fixed size-band colors. Public is about 59% of the total |
| Decomposition tree | Analyze Total Employees Laid Off; Explain by `Region`, `country`, `industry`, `company`, `Company Size Band` | Pre-expand Region → country → industry → company. `Company Size Band` stays available for the proposal's stage → industry → company path |

## Page 5: How Severe

Answers: who cut the deepest share, and does funding matter?

```
[ slicers ]
[ Histogram: % laid off ][ Shutdowns card + shutdowns by year (column) ]
[ Scatter: funds raised vs laid off ][ Bar: median % laid off by industry ]
```

| Visual | Fields | Notes |
|---|---|---|
| Histogram | `percentage_laid_off` → New group → Bins, size 0.1. Then column chart: X bins, Y Layoff Events | Power BI has no histogram visual. Binned columns are the standard workaround. The 1.0 bin is shutdowns |
| Card + column | Shutdowns; column X `Date[Year]`, Y Shutdowns | |
| Scatter | Values `company`, X Max of `funds_raised`, Y Total Employees Laid Off, Size Average % Laid Off | Log scale on both axes (Format → X/Y axis → Scale type), because funding spans $0.7M to $122B. Use Max, not Sum: `funds_raised` repeats on each of a company's events |
| Bar | Y `industry`, X Median % Laid Off; also by `Company Size Band` | Visual-level filter: Layoff Events ≥ 20, so small industries don't top the chart by chance |
| (Stretch) FRED rate | Line of the Fed funds rate by month, stacked under a monthly layoffs line | Separate chart with the same x-axis. Never a dual axis |

---

## Power BI Service dashboard (pin these)

1. The 5 KPI cards (page 1)
2. Monthly line with rolling average (page 3)
3. Point map (page 2)
4. Heat map (page 3)
5. Doughnut by size band (page 4)

## Checklist: proposal section 6 → page

| Required visual | Page |
|---|---|
| Bar chart | 1, 2 (top companies, top countries) |
| Point map | 2 |
| Line chart | 1, 3 |
| Column chart | 4 (clustered by year), also 1, 3, 5 |
| Doughnut chart | 4 |
| Decomposition tree | 4 |
| Heat map | 3 |
| Pie, histogram, scatter | 2, 5, 5 |
