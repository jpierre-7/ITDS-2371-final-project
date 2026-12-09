# Project context

Solo Power BI final project for ITDS 2371. Full plan: `docs/proposal.pdf`. Folder layout: `README.md`.

- Tool: Power BI Desktop (Power Query + DAX), published to Power BI Service. No app code.
- Data: Kaggle "Layoffs Dataset" by swaptr (Layoffs.fyi), one row per layoff event, filtered to Mar 2020 to Dec 2025.
- Deliverables: one Canvas zip with the .pbix, the `report/` .pbip folder and the PowerPoint (submitted 12/8). The Service report + dashboard live in the user's My workspace; class sharing was skipped (free license, trial expired).
- Report pages: Executive Summary (KPI cards + slicers), Where, When, Who, How Severe.
- Required visuals: bar, point map, line, column, doughnut, decomposition tree, heat map (matrix), plus pie, histogram, scatter.

## Cleaning rules (from the proposal)

- Blank `total_laid_off` / `percentage_laid_off` stay blank, never 0.
- Blank or "Unknown" industry and stage become an explicit "Unknown".
- `percentage_laid_off` is a decimal from 0 to 1. Shutdown = 1.

## Deadlines

- 12/04 to 12/05: progress check + in-class presentation
- 12/12: final presentation and submission

## Working rules

- The user is on Linux; Power BI Desktop runs on a Windows helper's PC. Claude edits the project as text: model in `report/PierreJohn_Project.SemanticModel/definition/*.tmdl`, report pages in `report/PierreJohn_Project.Report/definition/` (PBIR). Desktop must be closed on the Windows side while files change, then reopened.
- Keep `powerquery/Layoffs.pq` and `dax/measures.md` in sync with the TMDL when either changes.
- Companies Affected is 2,849, not 2,856: Power BI ignores letter case, so 7 companies spelled two ways count once.
