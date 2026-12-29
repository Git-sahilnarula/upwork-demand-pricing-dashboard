# DAX measures

All measures live on the `job_skills` table in the Data Model. `job_skills` has one row per job per matched skill (jobs with no matching skill get the skill "Unmatched").

## Counts and medians

```
Jobs = DISTINCTCOUNT(job_skills[job_id])
Fixed Jobs with Budget = COUNT(job_skills[budget_clean])
Median Fixed Budget = MEDIAN(job_skills[budget_clean])
Hourly Jobs with Rate = COUNT(job_skills[hourly_clean])
Median Hourly Rate = MEDIAN(job_skills[hourly_clean])
```

`budget_clean` ignores budgets above $50,000 and `hourly_clean` ignores hourly rates above $200. Those rows are flagged, not deleted.

## Market size

```
Market Size Fixed = [Fixed Jobs with Budget] * [Median Fixed Budget]
Market Size Matched = CALCULATE([Market Size Fixed], KEEPFILTERS(job_skills[Skill] <> "Unmatched"))
```

A proxy for how much money is typically posted for a skill. `KEEPFILTERS` keeps the pivot's own skill filter, so the Unmatched row comes out blank.

## Reliable hourly rate (hides small samples)

```
Hourly Rate Reliable =
IF([Hourly Jobs with Rate] >= 500,
   CALCULATE([Median Hourly Rate], KEEPFILTERS(job_skills[Skill] <> "Unmatched")))
```

## Demand shift between two stable windows

```
Jobs A = CALCULATE([Jobs], job_skills[Period] = "A: 8 Feb - 23 Mar")
Jobs B = CALCULATE([Jobs], job_skills[Period] = "B: 3 Apr - 20 May")
Share A = DIVIDE([Jobs A], CALCULATE([Jobs A], ALL(job_skills[Skill])))
Share B = DIVIDE([Jobs B], CALCULATE([Jobs B], ALL(job_skills[Skill])))
Share Change = [Share B] - [Share A]
Relative Change = DIVIDE([Share B] - [Share A], [Share A])
Rel Change Reliable =
IF([Jobs A] >= 500,
   CALCULATE([Relative Change], KEEPFILTERS(job_skills[Skill] <> "Unmatched")))
Rel Change Size =
IF(ISBLANK([Rel Change Reliable]), BLANK(), ABS([Rel Change Reliable]))
```

Share of jobs is used instead of raw counts because data collection was uneven across months.

## Outlier sensitivity check

```
Median Budget No Cutoff = MEDIAN(job_skills[budget])
Median Budget Cap 10k = CALCULATE(MEDIAN(job_skills[budget]), job_skills[budget] <= 10000)
Median Hourly No Cutoff = MEDIAN(job_skills[hourly_mid])
Median Hourly Cap 100 = CALCULATE(MEDIAN(job_skills[hourly_mid]), job_skills[hourly_mid] <= 100)
```

Result: moving the cutoffs changes medians by at most $1.50/h and changes no ranking.
