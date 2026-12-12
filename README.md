# What counts as two-thirds? Section 134 of Nigeria's Constitution in Lean 4

A Nigerian presidential candidate needs more than the highest number of votes. Section 134(2)(b) of the 1999 Constitution also requires not less than one-quarter of the votes in at least two-thirds of the States "and the Federal Capital Territory, Abuja".[^1] The rule have been to the Supreme Court over what those words mean twice, in 1979 under an earlier law and again in 2023.[^2]

This writing traces what follows from each reading. The author advances that a proof assistant cannot tell a court which reading is right, but it can show exactly what each reading costs, and that this is useful to a lawyer. Sections 1 and 2 set out the rule and the model; 3 reports the results; 4 and 5 anticipate an objection and state the limits.

## 1. Three open words

The rule leaves at least 3 questions to the reader, namely:

i) **Two-thirds of what number?** In 1979 there were 19 States. Two-thirds of 19 is 12⅔. Shehu Shagari had a quarter in 12 States and 19.94% in Kano, the thirteenth. FEDECO took a quarter of two-thirds of the votes in Kano.[^3]

ii) **Is the FCT one more State, or a separate hurdle?** In 2023 the petitioners argued for a separate hurdle. The Supreme Court rejected the argument, reading the FCT as one of the group, in line with section 299.[^4]

iii) **What is "a majority of votes" in a State?** This one matters only if nobody wins the first ballot, because section 134(3)(b) picks the second candidate by it.[^5] More than half, the most of all, or the most among those still in the race?

## 2. The model

Each question is a parameter in the Lean code. Who is deemed elected, under each reading, for 1979 and for 2023, is a theorem checked by the kernel.

Some theorems are about these 2 elections. Others hold for any election that could ever be returned: at most one candidate can be deemed elected; a winner who gains more votes does not lose the office; and with two-thirds rounded up, demanding the FCT separately is never easier than counting it as a State.

## 3. What the kernel found

| Election | Reading | Result |
|---|---|---|
| 1979 | Round up to 13 States | Nobody elected on the first ballot |
| 1979 | FEDECO's 12⅔ | NPN elected, with Kano as the thirteenth |
| 2023 | FCT is one of the States | APC elected, however two-thirds is rounded |
| 2023 | FCT is a separate requirement | Nobody elected on the first ballot |

The last row is where it gets interesting. APC had a quarter in 29 States but only 19.76% in the FCT. Had the petitioners succeeded, APC would have gone to a second election. Against whom?

The answer depends on a word that never had to be decided, because no second election was held. If "majority" means more than half, the second candidate is the Labour Party, which crossed half the vote in 8 units against PDP's 4. If it means the most votes of all, each of them led in 12 units, the tie is broken on total votes, and the second candidate is PDP. If it means the most votes among the remaining candidates, with APC set aside, PDP led in 22 units and the Labour Party in 14. So 1 reading sends the Labour Party forward and 2 send PDP. The result is the same if the FCT is left out of the count.

All this is to say that the FCT question, had it gone the other way, would have opened a second dispute immediately behind it.

There is also a point about 1979. Abba Aji JSC, concurring in 2023, quotes a passage of Obaseki JSC in *Awolowo v Shagari* on the computation.[^6] The quoted passage rejects the 12⅔ construction as one that "may be correct in the abstract" but is unreal in relation to the Constitution and the Electoral Decree. That is the method on which the 1979 declaration rested. The writer has not read the full 1979 judgment for this version, and so makes no claim about how the passage sits with the majority, or whether it is correctly attributed.

## 4. An objection

An objection might be that all of this is arithmetic, and a spreadsheet could do it. Granted that the sums are easy. The response to that would be that a spreadsheet shows you one answer to one version of the question, and hides the choice that was made. Here the choice is written into the statement of each theorem, and the reader cannot get result without seeing it. A spreadsheet also cannot prove that no possible set of returns elects 2 candidates.

On paper, a formal model looks neutral. Practically, the person who writes the parameters decides which readings exist at all. A reading that nobody thought of is simply missing.

## 5. What this does not do

- It does not say which reading is right in law.
- It does not test whether the figures are true. Rigging, over-voting and uploads to the IReV portal are outside it.
- State figures for 2023 are published accounts of INEC's announcements, not Form EC8D scans. Checking found errors in both published tables used; 8 figures in the first were corrected against INEC's zonal totals. One gap stays open: INEC's report puts APC's North West total 10,929 below the sum of the State figures. A theorem shows that no verdict on APC changes even if each of the 7 States lost the whole amount.
- The 1979 figures are percentages from a secondary source, and 4 of its State rows do not add to 100% (Bauchi, Imo, Kwara, Plateau). The 12 States where NPN passed match the list in the petitioner's evidence.
- Percentages for 2023 are of valid votes. If "votes cast" includes rejected ballots, narrow States such as Adamawa, above the line by about 96 votes, could fall below it. APC would still pass with every total 4% higher.
- The Constitution text used is a consolidated edition, which prints "at the election each of" where one would expect "in each of". It is quoted as printed.

Conclusively, the value here is not that the computer has decided anything. It is that the next person to argue section 134 can see, before filing, what each reading would do.

## Run it

- Explorer: open `site/index.html`. It works offline.
- Proofs: install [elan](https://github.com/leanprover/elan), then `lake build`.
- Checks: `python -I tools/check_totals.py` and, with the sources downloaded (see `sources/SOURCES.md`), `python -I tools/check_quotes.py`.

## Related work

The [Lean Law Map](https://lszoszk.github.io/lean-law-map/) records other work on African law in Lean, including the Constitution of Kenya, Cameroonian payroll rules, South Africa and Botswana, and Lexifina's cross-reference checks over 7 countries, Nigeria among them. This project adds a model of one Nigerian rule with its contested readings.

## How this was made

The Lean code, the Python tools and the first draft of this text were written by Claude (Anthropic), working under the author's direction. The author set the question and is responsible for checking the law. `docs/SPOTCHECK.md` lists what has to be checked by hand.

[^1]: Constitution of the Federal Republic of Nigeria 1999 (as altered), s 134(2)(b).
[^2]: *Awolowo v Shagari* (1979) 6-9 SC 51; *Atiku v INEC (No 2)* [2023] 19 NWLR (Pt 1917) 1, SC/CV/935/2023.
[^3]: The method is described in the passage from Obaseki JSC quoted in *Atiku* (n 2).
[^4]: *Atiku* (n 2); *Obi v INEC (No 2)* [2023] 19 NWLR (Pt 1917) 711, SC/CV/937/2023; 1999 Constitution (n 1), s 299.
[^5]: 1999 Constitution (n 1), s 134(3)(b).
[^6]: *Atiku* (n 2) (Abba Aji JSC), quoting *Awolowo* (n 2) (Obaseki JSC).
