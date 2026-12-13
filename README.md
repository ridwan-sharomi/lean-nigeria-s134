# What counts as two-thirds? Section 134 of Nigeria's Constitution in Lean 4

Ridwan Oluwabusayo Sharomi, European Master's Programme in Human Rights and Democratisation, Global Campus of Human Rights, Venice.

A Nigerian presidential candidate needs more than the highest number of votes. Section 134(2)(b) of the 1999 Constitution also requires not less than one-quarter of the votes in at least two-thirds of the States "and the Federal Capital Territory, Abuja".[^1] The rule has been to the Supreme Court over what those words mean at least 3 times: in 1979 under an earlier law, in 2005, and again in 2023.[^2]

This writing traces what follows from each reading. The author advances that a proof assistant cannot tell a court which reading is right, but it can show exactly what each reading costs, and that this is useful to a lawyer. Sections 1 and 2 set out the rule and the model; 3 reports the results for 1979 and 2023; 4 traces every election held under the section; 5 and 6 anticipate an objection and state the limits. A separate review, `docs/REVIEW.md`, reads the project against the 1979 judgment.

## 1. Three open words

The rule leaves at least 3 questions to the reader, namely:

i) **Two-thirds of what number?** In 1979 there were 19 States. Two-thirds of 19 is 12⅔. Shehu Shagari had a quarter in 12 States and 19.94% in Kano, the thirteenth. FEDECO took a quarter of two-thirds of the votes in Kano, and the lead judgment agreed.[^3] The petitioner said Shagari's own Kano votes should be cut to two-thirds as well: 162,282 against 203,460.[^3]

ii) **Is the FCT one more State, or a separate hurdle?** In 2023 the petitioners argued for a separate hurdle. The Supreme Court rejected the argument, reading the FCT as one of the group, in line with section 299.[^4]

iii) **What is "a majority of votes" in a State?** This one matters only if nobody wins the first ballot, because section 134(3)(b) picks the second candidate by it.[^5] More than half, the most of all, or the most among those still in the race?

## 2. The model

Each question is a parameter in the Lean code. Who is deemed elected, under each reading, in each election, is a theorem checked by the kernel.

Some theorems are about particular elections. Others hold for any election that could ever be returned, namely:

i) at most one candidate can be deemed elected;
ii) a winner who gains more votes does not lose the office;
iii) with two-thirds rounded up, demanding the FCT separately is never easier than counting it as a State;
iv) voiding the election in a State never helps anyone meet the spread, following *Buhari v Obasanjo*, where the Supreme Court held that voiding States does not change the base of the calculation;[^7] the theorem holds national totals fixed, so it says nothing about who has the highest votes;
v) the petitioner's 1979 method, scaling both sides, is exactly the same as rounding up to 13.

The last one is the writer's own. It shows that, arithmetically, the 12⅔ fight came down to a single choice: whether the candidate's own votes in the thirteenth State are scaled too. The judges also divided on whether a "State" is a territory or a body of votes, which no theorem settles.

## 3. What the kernel found

| Election | Reading | What the rule deems | What the court did |
|---|---|---|---|
| 1979 | Round up to 13 States, or the petitioner's scaling | Nobody elected on the first ballot | Not adopted by the lead judgment, which said it would have saved the result as substantial compliance anyway |
| 1979 | FEDECO's 12⅔ | NPN elected, with Kano as the thirteenth | Upheld by the lead judgment |
| 2023 | FCT is one of the States | APC elected, however two-thirds is rounded | Upheld |
| 2023 | FCT is a separate requirement | Nobody elected on the first ballot | Rejected |

The last row is where it gets interesting. APC had a quarter in 29 States but only 19.76% in the FCT. Had the petitioners succeeded, APC would have gone to a second election. Against whom?

The answer depends on a word that never had to be decided, because no second election was held. If "majority" means more than half, the second candidate is the Labour Party, which crossed half the vote in 8 units against PDP's 4. If it means the most votes of all, each of them led in 12 units, the tie is broken on total votes, and the second candidate is PDP. If it means the most votes among the remaining candidates, with APC set aside, PDP led in 22 units and the Labour Party in 14. So 1 reading sends the Labour Party forward and 2 send PDP. The result is the same if the FCT is left out of the count.

All this is to say that the FCT question, had it gone the other way, would have opened a second dispute immediately behind it.

There is also a point about 1979. Abba Aji JSC, concurring in 2023, quotes a passage of Obaseki JSC in *Awolowo v Shagari* on the computation.[^6] The attribution is largely right. The quoted passage corresponds to Obaseki JSC's holdings (1) and (2) in the NigeriaLII summary, with differences in wording, the sharpest being "does not appear to me" in 2023 where the summary reads "It appears to me".[^3] Obaseki JSC dismissed the appeal "for different reasons from the lead judgment", and in a further holding, not quoted in 2023, said that "Two-thirds of nineteen, to avoid any disharmony gives thirteen."[^3] The lead judgment went the other way and accepted 12⅔. Ironically, the 1979 opinion cited in 2023 on the computation is a separate opinion that rejected the method the lead judgment upheld.

This does not make the 2023 decision wrong; the issue there was the FCT, and rounding was never in contest. It does mean the rounding question under s.134 is still open. Two-thirds of 37 is 24⅔, and in the decisions reviewed here no court has had to say whether that is 24 and a part, or 25.

Just as well, the first row of the table needs reading with care. The lead judgment added that, even if the rule had not been met, it would have applied the Decree's substantial-compliance section and upheld the return.[^3] Obaseki JSC found non-compliance and still dismissed the appeal, because its effect on the result was not proved.[^3] The rule deems. The court decides.

## 4. Every election since 2003

Has the spread requirement ever decided a presidential election under the 1999 Constitution? From all indications, no.

| Election | Declared winner | Units with a quarter | Spare over 25 | Closest pass | Closest miss | State figures from |
|---|---|---|---|---|---|---|
| 2003 | PDP | 32 of 37 | 7 | Yobe | Sokoto, about 14 votes short | 1 secondary table |
| 2007 | | | | | | none found |
| 2011 | PDP | 31 States (press report) | | | | INEC annexure not found |
| 2015 | APC | 27 of 37 | 2 | Ekiti | Imo | INEC's own sheet |
| 2019 | APC | 34 of 37 | 9 | Ebonyi, by about 943 votes | Rivers | a secondary table, checked |
| 2023 | APC | 29 of 37 | 4 | Adamawa, by about 96 votes | Edo | 2 secondary tables, reconciled |

Every winner who can be checked is deemed elected under all 3 ways of counting two-thirds. Each of these is an answer-key theorem: an error in the data or the rule that changed the verdict would make the build fail. The tightest year was 2015, with 2 States to spare. Only in 2023 does a reading change a verdict, and the Supreme Court rejected that reading. For 2003 and 2015, where rejected ballots by State were found (INEC's own sheet for 2015, the secondary table for 2003), counting them as votes cast changes nothing.

For 2011 the State figures could not be found. A press report of INEC's declaration says the winner had a quarter in 31 States;[^8] Lean proves that 31 of 37 is enough on any rounding. For 2007 no State figures were found at all, so compliance with s.134(2)(b) cannot be checked from the public record. That is a finding in itself.

3 elections are left out. 1983 and 1999 were held before this Constitution came into force on 29 May 1999,[^9] so s.134 did not govern them. 1993 was annulled before a winner was declared.[^10]

## 5. An objection

An objection might be that all of this is arithmetic, and a spreadsheet could do it. Granted that the sums are easy. The response to that would be that a spreadsheet shows you one answer to one version of the question, and hides the choice that was made. Here the choice is written into the statement of each theorem, and the reader cannot get the result without seeing it. A spreadsheet also cannot prove that no possible set of returns elects 2 candidates.

On paper, a formal model looks neutral. Practically, the person who writes the parameters decides which readings exist at all. A reading that nobody thought of is simply missing.

## 6. What this does not do

- It does not say which reading is right in law.
- It does not test whether the figures are true. Rigging, over-voting and uploads to the IReV portal are outside it.
- Only the 2015 State figures are INEC's own. The rest are published accounts of INEC's announcements, not Form EC8D scans, and 2003 rests on one table. For 2023, checking found errors in both published tables used; 8 figures in the first were corrected against INEC's zonal totals. One gap stays open: INEC's report puts APC's North West total 10,929 below the sum of the State figures. A theorem shows that no verdict on APC changes even if each of the 7 States lost the whole amount.
- The 1979 figures are percentages from a secondary source, and 4 of its State rows do not add to 100% (Bauchi, Imo, Kwara, Plateau). The 12 States where NPN passed match the list in the petitioner's evidence, and Kano's 19.94% matches the figures in the judgment itself.
- Percentages are of valid votes. For 2023, if "votes cast" includes rejected ballots, narrow States such as Adamawa, above the line by about 96 votes, could fall below it. APC would still pass with every total 4% higher.
- The second election under s.134(4) and (5), and its time limit, are not modelled.
- The 1979 judgment used is NigeriaLII's summary of holdings, not the full reasoned judgment.
- The Constitution text used is a consolidated edition, which prints "at the election each of" where one would expect "in each of". It is quoted as printed.

Conclusively, the computer has decided nothing here. What it gives the next person to argue section 134 is a view, before filing, of what each reading would do, and of how close the country has come to the line.

## Run it

- Explorer: open `site/index.html`. It works offline.
- Proofs: install [elan](https://github.com/leanprover/elan), then `lake build`.
- Checks: `python -I tools/check_totals.py` and, with the sources downloaded (see `sources/SOURCES.md`), `python -I tools/check_quotes.py`.

## Related work

The [Lean Law Map](https://lszoszk.github.io/lean-law-map/) records other work on African law in Lean, including the Constitution of Kenya, Cameroonian payroll rules, South Africa and Botswana, and Lexifina's cross-reference checks over 7 countries, Nigeria among them. This project adds a model of one Nigerian rule with its contested readings.

## How this was made

The Lean code, the Python tools and the first draft of this text were written by Claude (Anthropic), working under the author's direction. The author set the question and is responsible for checking the law. `docs/SPOTCHECK.md` lists the items to be checked by hand, and the author reports that those checks were completed on 13 December 2026.

[^1]: Constitution of the Federal Republic of Nigeria 1999 (as altered), s 134(2)(b).
[^2]: *Awolowo v Shagari* (SC.62/1979) [1979] NGSC 11, (1979) 6-9 SC 51, (1979) All NLR 105; *Buhari v Obasanjo* (2005) 13 NWLR (Pt 941) 1; *Atiku v INEC (No 2)* [2023] 19 NWLR (Pt 1917), SC/CV/935/2023 (the copy used does not show the first page; Abba Aji JSC at 873-878).
[^3]: *Awolowo* (n 2), NigeriaLII summary: ground of appeal 3; lead judgment, holdings (4), (7) and (9); Obaseki JSC, holdings (1)-(3) and (11). The 2023 quotation is in *Atiku* (n 2), PDF pp 77-78.
[^4]: *Atiku* (n 2); *Obi v INEC (No 2)* [2023] 19 NWLR (Pt 1917) 711, SC/CV/937/2023; 1999 Constitution (n 1), s 299.
[^5]: 1999 Constitution (n 1), s 134(3)(b).
[^6]: *Atiku* (n 2), PDF p 77 (Abba Aji JSC), quoting *Awolowo* (n 2) (Obaseki JSC).
[^7]: *Buhari* (n 2), as quoted in *Atiku* (n 2), PDF p 77.
[^8]: "Nigeria's INEC issues voting results of 2011 presidential election", USAfrica Online (18 April 2011).
[^9]: 1999 Constitution (n 1), s 320; the dates of the 1983 and 1999 elections are from the Wikipedia pages listed in `sources/SOURCES.md`.
[^10]: "1993 Nigerian presidential election", Wikipedia (secondary).
