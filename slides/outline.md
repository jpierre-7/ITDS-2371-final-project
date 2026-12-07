# Slides outline

Final presentation on 12/12. Time limit: 10 minutes. 12 slides at about 50 seconds each. Slides 1 to 5 take about 3 minutes, slides 6 to 11 about 6, slide 12 about 1.
For the 12/04 progress check, use slides 1 to 5 plus one finding slide.

Each slide's title states its finding, not just its topic. The "Visual" column names a screenshot of the Power BI report page (`docs/report-plan.md`).
The numbers were computed from `data/layoffs.csv` using the same rules as the Power Query and DAX code. Confirm them against the report before presenting.

| # | Title | Visual | Talking points |
|---|---|---|---|
| 1 | Tech Layoffs 2020 to 2025: Where, When and Who | Report cover or Executive Summary screenshot | John Pierre, ITDS 2371, Fall 2026. Power BI Desktop + Service |
| 2 | Four questions | Text: the 4 business questions | Where and in which industries? When were the waves, and has it slowed? Who cut the deepest share? Do big funded firms cut more people, or do startups cut a bigger share? |
| 3 | 4,258 layoff events from Layoffs.fyi | Small table of the 8 columns used | Kaggle swaptr/layoffs-2022, downloaded 12/02. One row per reported layoff. Filtered to Mar 2020 to Dec 2025 |
| 4 | Cleaning: 4,675 raw rows → 4,258 events | Flow: 4,675 raw → 4,268 in date range → 4,262 after exact duplicates → 4,258 after 4 near-duplicates | Blanks kept blank, not 0. Locations standardized for the map ("SF Bay Area" → San Francisco, ", Non-U.S." removed). Missing categories become "Unknown" |
| 5 | Model: one fact table + a Date table, 10 measures | Model view screenshot + measure list | Region, Size Band and Shutdown Flag columns. YoY and rolling 3-month average use the Date table |
| 6 | 800,857 people laid off across 2,849 companies | Executive Summary page | Minimum count: 35% of events report no headcount. Median cut was 17% of staff. 339 companies shut down entirely |
| 7 | The biggest wave hit in Q1 2023; layoffs have fallen every year since | Monthly line with rolling average | Three waves: pandemic Q2 2020 (60k), late 2022 to early 2023 (Jan 2023 alone: 89,709, the largest month), and a smaller one in Jan 2024. 2021 was the quiet year (15.8k). 2024 was down 42% and 2025 down 20% |
| 8 | Seven in ten laid-off workers were at U.S. companies | Map + top countries bar | U.S. 69%, India 8%, Germany 4%, UK 3%. Caveat: this is company headquarters, not where the employees worked |
| 9 | Four companies account for 18% of all layoffs | Top companies bar + industry columns | Intel 43k, Amazon 42k, Microsoft 30k, Meta 25k. Top industries: Hardware, Retail, Consumer, Transportation. "Other" ranks 3rd, a limit of the source's categories |
| 10 | Public companies cut the most people; startups cut the deepest | Doughnut by size band + median % by stage | Public companies: 59% of everyone laid off, but a median cut of 10%. Startups: median cut of 31%, and 160 of the 339 shutdowns (47%) |
| 11 | More funding means bigger layoffs but a smaller share of staff | Funding scatter (log axes) | Across 1,726 companies, more funding goes with more people laid off (rank correlation 0.49) and with a smaller % cut (−0.36). This is association, not causation |
| 12 | Limits and takeaways | Text | Limits: news-reported layoffs only, mostly U.S. tech, 35% missing counts, HQ location only. Takeaways: (1) layoffs come in waves and the 2023 peak has passed, (2) big public firms drive the headcount, (3) startups carry the risk of shutting down. Then the dashboard link and Q&A |

## Optional slides (if time allows or someone asks)

- Power BI Service dashboard: screenshot of the pinned tiles and the share link.
- FRED interest rates (stretch goal): Fed funds rate and monthly layoffs as two stacked charts, not one dual-axis chart.
- Industries hit deepest: by median % cut, Energy 25%, Travel and Real Estate 22% (industries with at least 20 events).
