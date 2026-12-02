# Project context

Solo Power BI final project for ITDS 2371. Full plan: `docs/proposal.pdf`. Folder layout: `README.md`.

- Tool: Power BI Desktop (Power Query + DAX), published to Power BI Service. No app code.
- Data: Kaggle "Layoffs Dataset" by swaptr (Layoffs.fyi), one row per layoff event, filtered to Mar 2020 to Dec 2025.
- Deliverables: `report/PierreJohn_Project.pbix`, a Power BI Service report + dashboard shared with the class, PowerPoint slides.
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

- The .pbix is binary: Claude cannot read or edit it. Help goes into M/DAX snippets the user pastes in, and `dax/measures.md`.
