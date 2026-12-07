# DAX

Requires the `Layoffs` query from `powerquery/Layoffs.pq`.
Each "Expected" value was computed from `data/layoffs.csv` with the same rules. Use them to check the model.

## 1. Date table

Modeling → New table:

```dax
Date =
ADDCOLUMNS (
    CALENDAR ( DATE ( 2020, 1, 1 ), DATE ( 2025, 12, 31 ) ),
    "Year", YEAR ( [Date] ),
    "Quarter", "Q" & QUARTER ( [Date] ),
    "Year Quarter", YEAR ( [Date] ) & " Q" & QUARTER ( [Date] ),
    "Month", FORMAT ( [Date], "MMM" ),
    "Month Number", MONTH ( [Date] ),
    "Year Month", FORMAT ( [Date], "YYYY-MM" )
)
```

Then:
1. Table tools → Mark as date table → `Date[Date]`.
2. Model view: drag `Date[Date]` onto `Layoffs[date]` (one-to-many, single direction).
3. Select `Date[Month]` → Column tools → Sort by column → `Month Number`.

The table starts on Jan 1, 2020, because time-intelligence functions need whole years. Layoffs data starts Mar 2020.

## 2. Calculated columns (on `Layoffs`)

Table view → select `Layoffs` → New column, once per block.

```dax
Region =
SWITCH (
    TRUE (),
    Layoffs[country] IN { "United States", "Canada" }, "North America",
    Layoffs[country] IN { "Mexico", "Brazil", "Chile", "Argentina", "Colombia", "Uruguay", "Peru", "Cayman Islands" }, "Latin America",
    Layoffs[country] IN { "United Kingdom", "Germany", "Sweden", "Netherlands", "France", "Ireland", "Estonia", "Norway",
        "Switzerland", "Spain", "Austria", "Denmark", "Poland", "Finland", "Portugal", "Czech Republic", "Luxembourg",
        "Cyprus", "Lithuania", "Romania", "Belgium", "Malta", "Ukraine", "Italy", "Greece", "Hungary", "Russia", "Bulgaria" }, "Europe",
    -- Middle East counts as Asia: the proposal has no separate region for it
    Layoffs[country] IN { "India", "Israel", "Singapore", "Indonesia", "China", "Japan", "United Arab Emirates", "Hong Kong",
        "Pakistan", "Malaysia", "South Korea", "Vietnam", "Turkey", "Saudi Arabia", "Philippines", "Thailand", "Bahrain", "Myanmar" }, "Asia",
    "Other"  -- Africa, Australia, New Zealand, Unknown
)
```

```dax
Company Size Band =
SWITCH (
    TRUE (),
    Layoffs[stage] IN { "Seed", "Series A", "Series B" }, "Startup",
    Layoffs[stage] = "Private Equity" || LEFT ( Layoffs[stage], 6 ) = "Series", "Growth",
    Layoffs[stage] = "Post-IPO", "Public",
    Layoffs[stage] IN { "Acquired", "Subsidiary" }, "Acquired",
    "Unknown"
)
```

```dax
Shutdown Flag = Layoffs[percentage_laid_off] = 1
```

`count_reported` already exists. It comes from Power Query.

For the histogram: right-click `percentage_laid_off` → New group → Bin, bin size 0.1. Desktop creates `percentage_laid_off (bins)` (0%, 10%, ... 100%; shutdowns land in the 100% bin).

Expected Total Employees Laid Off by group:

| Region | Laid off | | Size Band | Laid off | | Year | Laid off |
|---|---|---|---|---|---|---|---|
| North America | 571,910 | | Public | 476,161 | | 2020 | 80,998 |
| Asia | 103,014 | | Growth | 128,791 | | 2021 | 15,823 |
| Europe | 101,304 | | Acquired | 77,979 | | 2022 | 164,120 |
| Latin America | 14,315 | | Unknown | 76,596 | | 2023 | 264,465 |
| Other | 10,314 | | Startup | 41,330 | | 2024 | 152,845 |
| | | | | | | 2025 | 122,606 |

## 3. Measures

Home → New measure, once per block. Store them on `Layoffs`.

```dax
Total Employees Laid Off = SUM ( Layoffs[total_laid_off] )
```
Expected: 800,857. This is a minimum: 1,474 events have no count.

```dax
Layoff Events = COUNTROWS ( Layoffs )
```
Expected: 4,256

```dax
Companies Affected = DISTINCTCOUNT ( Layoffs[company] )
```
Expected: 2,849. Power BI compares text ignoring letter case, so 7 companies spelled two ways in the CSV (7Shifts/7shifts, UiPath/UIPath and others) count once.

```dax
Average % Laid Off = AVERAGE ( Layoffs[percentage_laid_off] )
```
Expected: 29.4%. Blanks are skipped. Format as Percentage.

```dax
Median % Laid Off = MEDIAN ( Layoffs[percentage_laid_off] )
```
Expected: 17.0%. Format as Percentage.

```dax
Shutdowns = CALCULATE ( COUNTROWS ( Layoffs ), Layoffs[Shutdown Flag] = TRUE () )
```
Expected: 339

```dax
% Events With Count = DIVIDE ( CALCULATE ( COUNTROWS ( Layoffs ), Layoffs[count_reported] = TRUE () ), [Layoff Events] )
```
Expected: 65.4% (2,782 of 4,256). Shows how complete the data is.

```dax
Laid Off Prior Year = CALCULATE ( [Total Employees Laid Off], SAMEPERIODLASTYEAR ( 'Date'[Date] ) )
```

```dax
YoY Change % = DIVIDE ( [Total Employees Laid Off] - [Laid Off Prior Year], [Laid Off Prior Year] )
```
Expected by year: 2021 −80.5%, 2022 +937.2%, 2023 +61.1%, 2024 −42.2%, 2025 −19.8%. 2020 is blank (no prior year).
2020 covers only Mar to Dec, so 2021's drop is slightly overstated.

```dax
Rolling 3-Month Avg Laid Off =
DIVIDE (
    CALCULATE ( [Total Employees Laid Off], DATESINPERIOD ( 'Date'[Date], MAX ( 'Date'[Date] ), -3, MONTH ) ),
    3
)
```
For the monthly line chart (x-axis `Date[Year Month]`). Mar and Apr 2020 come out low, because the data starts in Mar 2020.

```dax
Peak or Last Label =
VAR m = [Total Employees Laid Off]
VAR peak = MAXX ( ALLSELECTED ( 'Date'[Year Month] ), [Total Employees Laid Off] )
VAR lastMonth = FORMAT ( CALCULATE ( MAX ( Layoffs[date] ), ALLSELECTED ( 'Date' ) ), "YYYY-MM" )
RETURN IF ( m = peak || SELECTEDVALUE ( 'Date'[Year Month] ) = lastMonth, m )
```
Labels only the peak month and the last month with data. Add it to the monthly line chart as a second Y series, stroke width 0, markers and data labels on for that series only.
Expected with no filters: 2023-01 (89,684) and 2025-12 (1,552).
