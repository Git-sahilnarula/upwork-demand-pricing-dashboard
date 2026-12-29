# Freelance Marketplace Demand & Pricing Intelligence (Excel)

An interactive Excel dashboard that analyses **733,085 Upwork job postings (Feb–Jul 2024)** to show which freelance skills are in demand, what they pay, and which skills are gaining or losing share.

Built with **Power Query, the Excel Data Model, DAX, PivotTables, PivotCharts and slicers**.

![Dashboard](images/dashboard.png)

## Key findings

- **Web Development is the largest market**: 81,404 jobs and the highest typical posted value (jobs × median budget).
- **Volume and value per job are different things.** Cold Calling & Sales (median budget $250) and Software Development ($300) are small in volume but high in ticket size. Video Editing has high volume but a low median budget ($60).
- **Analytics and BI skills pay well by the hour:** Analytics $33.5/h, Power BI $32.5/h, Dashboards / BI $32.5/h, against a $22.5/h overall median. Each rate rests on 500+ hourly postings.
- **Demand shift** between two stable windows (8 Feb–23 Mar vs 3 Apr–20 May): Data Analysis gained **34.7%** in share of jobs, Data Entry lost **23.8%**, Excel-titled jobs lost 8.7%. The share of unmatched jobs fell 2.1%, so only changes beyond about 5% are treated as real.
- **Results are robust to outlier cutoffs.** Changing the budget cap ($10k / $50k / none) and the hourly cap ($100 / $200 / none) moves medians by at most $1.50/h and changes no ranking.

## What is in this repo

| Path | Contents |
|---|---|
| `Upwork Demand and Pricing Dashboard.xlsx` | The full workbook, attached to the [v1.0 Release](https://github.com/Git-sahilnarula/upwork-demand-pricing-dashboard/releases/tag/v1.0) (95 MB, too large for the repo itself) |
| `Dashboard.pdf` | One-page PDF export of the dashboard |
| `power_query/job_skills.m` | Power Query (M) that extracts skills from job titles and builds the model table |
| `dax_measures.md` | Every DAX measure used, with a short explanation |
| `skills_keywords.csv` | The keyword table used to match skills (264 keywords) |
| `images/` | Dashboard screenshots |

## How it works

1. **Power Query** combines the 3 source CSV files, removes 50 malformed rows and about 11% duplicate postings (by job link), cleans dates and countries, and flags outliers instead of deleting them (budget above $50,000, hourly rate above $200).
2. **Skill extraction:** a keyword table assigns skills to job titles. Short or ambiguous keywords use whole-word matching (for example `w:ai` so that "email" does not match "AI"). A job with two skills counts under both. About 77% of jobs get at least one skill.
3. **Data Model and DAX:** measures calculate job counts, medians (not averages), market size, and share change between periods.
4. **Dashboard:** PivotCharts and KPI cards are connected to a country slicer.

## Data

Source: Kaggle, "All Upwork Job Postings" by asaniczka (3 CSV files, 8 columns: title, link, published_date, is_hourly, hourly_low, hourly_high, budget, country).
Data by asaniczka on Kaggle, licensed under the [ODC Attribution License (ODC-By)](https://opendatacommons.org/licenses/by/1-0/index.html). The workbook in the Release embeds a cleaned copy of this data, so the same attribution applies to it. The raw CSV files are not stored in this repo; download them from Kaggle if you want to rebuild the workbook.

## Limitations

- Skills come from job **titles only**, so vague titles are unmatched and broad keywords (for example Mobile App, Languages) can inflate counts.
- Budgets are what clients **posted**, not what freelancers earned. The dataset has no proposals or competition data, so demand is measured but supply is not.
- Data collection was uneven: there is a gap from 25 March to 1 April and a lower collection rate from 21 May. Monthly totals are therefore unreliable, and trends use **share of jobs** in two stable windows.
- The trend windows are about six weeks each, so they show short-term shifts, not long-term trends.
- "Market size" is a proxy (job count × median budget), not revenue.
- A few country codes (for example ECU, ETH) were not mapped to names.

## How to reproduce

1. Download the 3 CSV files from Kaggle and put them in one folder.
2. Open the workbook, go to **Data → Get Data → Launch Power Query Editor**, and point the folder query to your folder.
3. Refresh. The `job_skills` query is slow (about 1 million rows), so turn AutoSave off and keep the laptop plugged in.

## Author

Sahil
LinkedIn: https://www.linkedin.com/in/sahilnarula06skn/
