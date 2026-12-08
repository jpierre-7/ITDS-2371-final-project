// Layoffs: cleaned fact table, one row per layoff event.
// Use: Home > New Source > Blank Query, rename it "Layoffs", open Advanced Editor, paste all of this,
// then change FilePath to where data/layoffs.csv sits on your machine.
//
// Expected result (check in the status bar / a card visual):
//   4,256 rows | Total laid off 800,857 | 2,849 distinct companies (Power BI ignores letter case) | 339 shutdowns | 2,782 rows with a count
let
    FilePath = "C:\Users\<you>\ITDS-2371-final-project\data\layoffs.csv",

    Source = Csv.Document(File.Contents(FilePath), [Delimiter = ",", Encoding = 65001, QuoteStyle = QuoteStyle.Csv]),
    Headers = Table.PromoteHeaders(Source, [PromoteAllScalars = true]),
    DropUnused = Table.RemoveColumns(Headers, {"date_added"}),

    // "Wayfair " and "Wayfair" must be one company
    Trimmed = Table.TransformColumns(DropUnused, {
        {"company", Text.Trim}, {"location", Text.Trim}, {"industry", Text.Trim},
        {"stage", Text.Trim}, {"country", Text.Trim}
    }),

    // Blank cells become null, never 0, so sums and averages are not understated
    BlanksToNull = Table.ReplaceValue(Trimmed, "", null, Replacer.ReplaceValue, Table.ColumnNames(Trimmed)),

    // en-US: the CSV dates are M/D/YYYY
    Typed = Table.TransformColumnTypes(BlanksToNull, {
        {"company", type text}, {"location", type text}, {"industry", type text},
        {"stage", type text}, {"country", type text}, {"source", type text},
        {"date", type date},
        {"total_laid_off", Int64.Type},
        {"percentage_laid_off", type number},
        {"funds_raised", type number}
    }, "en-US"),

    // percentage_laid_off must be 0 to 1; anything else becomes blank (none today)
    ValidPct = Table.TransformColumns(Typed, {
        {"percentage_laid_off", each if _ <> null and (_ < 0 or _ > 1) then null else _, type number}
    }),

    // Two rows carry a later report's date. The source article and date_added give the real one.
    Redated = Table.TransformColumnTypes(
        Table.ReplaceValue(ValidPct, each [date], each
            if [company] = "Nomad Health" and [date] = #date(2023, 10, 20) and [total_laid_off] = 119 then #date(2023, 2, 9)
            else if [company] = "Cart.com" and [date] = #date(2023, 1, 10) and [total_laid_off] = 25 then #date(2023, 11, 16)
            else [date], Replacer.ReplaceValue, {"date"}),
        {{"date", type date}}),

    InRange = Table.SelectRows(Redated, each [date] >= #date(2020, 3, 1) and [date] <= #date(2025, 12, 31)),

    // Exact duplicates: same company, date and count
    Deduped = Table.Distinct(InRange, {"company", "date", "total_laid_off"}),

    // Near duplicates: same company and count, reported again 1 to 10 days later. Keep the first report.
    NearDupes = {
        {"Redesign Health", #date(2024, 2, 23)},
        {"Navan", #date(2023, 12, 6)},
        {"Kenko Health", #date(2023, 8, 30)},
        {"Pear Therapeutics", #date(2022, 11, 16)}
    },
    NoNearDupes = Table.SelectRows(Deduped, each not List.Contains(NearDupes, {[company], [date]})),

    // Same company and day reported twice, one copy with no count (checked against the news sources). Drop that copy.
    SameDayDupes = {
        {"Xendit", #date(2024, 1, 22)},
        {"Bybit", #date(2022, 6, 20)}
    },
    NoSameDayDupes = Table.SelectRows(NoNearDupes, each not ([total_laid_off] = null and List.Contains(SameDayDupes, {[company], [date]}))),

    Countries = Table.ReplaceValue(NoSameDayDupes, "UAE", "United Arab Emirates", Replacer.ReplaceValue, {"country"}),

    // "Bengaluru, Non-U.S." -> "Bengaluru"; also keeps the first city if several are listed
    City = Table.AddColumn(Countries, "city", each
        let c = if [location] = null then null else Text.Trim(List.First(Text.Split([location], ",")))
        in  if c = "SF Bay Area" then "San Francisco"
            else if c = "Tampa Bay" then "Tampa"
            else c,
        type text),

    // "Portland, United States" geocodes better than "Portland" alone. Set Data Category = Place.
    MapLocation = Table.AddColumn(City, "map_location", each Text.Combine({[city], [country]}, ", "), type text),

    // Keep missing categories visible in visuals
    Unknowns = Table.ReplaceValue(MapLocation, null, "Unknown", Replacer.ReplaceValue, {"industry", "stage", "country"}),

    CountReported = Table.AddColumn(Unknowns, "count_reported", each [total_laid_off] <> null, type logical)
in
    CountReported
