// job_skills: one row per job per matched skill (Unmatched if none).
// Reads the cleaned base query "sample upwork dataset" and the keyword table "Skills_Lookup".
// Keywords starting with "w:" are matched as whole words, all others as substrings.
let
    Source = #"sample upwork dataset",
    Jobs = Table.SelectColumns(Source, {"title", "published_date", "Month", "country", "is_hourly", "budget", "budget_clean", "hourly_mid", "hourly_clean"}),
    Codes = [USA="United States", GBR="United Kingdom", AUS="Australia", IND="India", CAN="Canada", ARE="United Arab Emirates", DEU="Germany", NLD="Netherlands", SAU="Saudi Arabia", PAK="Pakistan", FRA="France", SGP="Singapore", UKR="Ukraine", ISR="Israel", ROU="Romania", ESP="Spain", CHE="Switzerland", CHN="China", ZAF="South Africa", ITA="Italy", IRL="Ireland", NZL="New Zealand", BRA="Brazil", TUR="Turkey", NGA="Nigeria", POL="Poland", PRT="Portugal", SWE="Sweden", NOR="Norway", DNK="Denmark", FIN="Finland", BEL="Belgium", AUT="Austria", GRC="Greece", JPN="Japan", KOR="South Korea", MYS="Malaysia", PHL="Philippines", THA="Thailand", VNM="Vietnam", IDN="Indonesia", BGD="Bangladesh", LKA="Sri Lanka", NPL="Nepal", EGY="Egypt", KEN="Kenya", GHA="Ghana", MEX="Mexico", ARG="Argentina", COL="Colombia", CHL="Chile", PER="Peru", RUS="Russia", CZE="Czech Republic", HKG="Hong Kong", QAT="Qatar", KWT="Kuwait", BGR="Bulgaria", HUN="Hungary", SRB="Serbia", LTU="Lithuania", EST="Estonia"],
    FixedCountry = Table.TransformColumns(Jobs, {{"country", each
        if _ = null or Text.Trim(_) = "" then "Unknown"
        else if Text.Length(_) = 3 and Record.HasFields(Codes, _) then Record.Field(Codes, _)
        else _, type text}}),
    WithId = Table.AddIndexColumn(FixedCountry, "job_id", 1, 1, Int64.Type),
    WithPeriod = Table.AddColumn(WithId, "Period", each
        if [published_date] = null then "Excluded"
        else if [published_date] >= #date(2024, 2, 8) and [published_date] <= #date(2024, 3, 23) then "A: 8 Feb - 23 Mar"
        else if [published_date] >= #date(2024, 4, 3) and [published_date] <= #date(2024, 5, 20) then "B: 3 Apr - 20 May"
        else if [published_date] >= #date(2024, 5, 21) then "C: 21 May onward"
        else "Excluded", type text),
    Keywords = Table.SelectRows(Skills_Lookup, each [Keyword] <> null and [Keyword] <> ""),
    KW = List.Buffer(Table.ToRows(Keywords)),
    WithSkills = Table.AddColumn(WithPeriod, "Skill", (r) =>
        let
            t = Text.Lower(if r[title] = null then "" else r[title]),
            words = Text.SplitAny(t, " -/,.:;()[]&|+!?""'–—")
        in
            List.Distinct(
                List.Transform(
                    List.Select(KW, (k) =>
                        let kw = Text.Lower(Text.Trim(k{1}))
                        in if Text.StartsWith(kw, "w:")
                           then List.Contains(words, Text.Range(kw, 2))
                           else Text.Contains(t, kw)),
                    (k) => k{0}
                )
            )
    ),
    Expanded = Table.ExpandListColumn(WithSkills, "Skill"),
    Unmatched = Table.ReplaceValue(Expanded, null, "Unmatched", Replacer.ReplaceValue, {"Skill"}),
    Result = Table.RemoveColumns(Unmatched, {"title"})
in
    Result
