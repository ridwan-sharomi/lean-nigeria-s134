# Review: the project read against the 1979 judgment

This note reviews version 1.0 of the project as a senior election lawyer would, now that the 1979 judgment is in hand. Each point says what the sources show, and what was done about it in version 1.1. Quotations are checked by `tools/check_quotes.py` against the downloaded files.

The source first. The 1979 document from NigeriaLII (*Awolowo v Shagari* (SC.62/1979) [1979] NGSC 11; (1979) All NLR 105) is a summary of holdings, set out as "HELD" points.[^1] It summarises the lead judgment, Obaseki JSC and Eso JSC. It does not name the author of the lead judgment, and says nothing of what the other 4 Justices wrote. Everything below is limited to that.

## 1. What the 1979 document settles

**The Obaseki attribution is correct.** The passage Abba Aji JSC quotes in 2023 corresponds to holdings (1) and (2) of Obaseki JSC's opinion in the summary.[^2] The wording differs in places; the sharpest is that the 2023 text reads "It therefore does not appear to me that" where the summary's holding (1) reads "It appears to me that". One of the 2 is a transcription slip, and only the full judgment can say which. The quotation also opens with a sentence close to the lead judgment's holding (2). Obaseki JSC "also dismissed the appeal but for different reasons from the lead judgment". In a further holding, (3), which the 2023 quotation does not include, he said that "Two-thirds of nineteen, to avoid any disharmony gives thirteen."[^1] Version 1.0 left this open, and SPOTCHECK item 4 asked for it. It is now closed.

**The 2023 citation points at a separate opinion's method.** The lead judgment accepted 12⅔: the Military Government "must be deemed to know that two-thirds of 19 States will be 122/3 of States" (the PDF's rendering of 12⅔).[^1] So the 1979 opinion one concurring Justice cited in 2023, introducing it as authority on "what constitutes one-quarter of the votes cast in each of at least two-thirds of all the States", is a separate opinion that rejected the method the lead judgment upheld. Whether the other 4 Justices of 1979 joined the lead judgment, the summary does not say. This is not to say the 2023 decision is wrong. The issue in 2023 was the FCT, and rounding was never in contest. Practically, it leaves the rounding question under s.134 without a clear 1979 answer.

**The 1979 outcome rested on 2 grounds, and the model captures 1.** The lead judgment held 12⅔ was met. It then added, at holding (9), that "even if we had found that there had been non-compliance with the said provision we would have evoked the provisions of Section III Sub-section (1) of the Decree" (evidently s.111, substantial compliance).[^1] Obaseki JSC found non-compliance and still dismissed the appeal, because "The Appellant has failed to satisfy the tribunal and this court that the non-compliance has affected the result of the election".[^1] Version 1.0's row "1979, round up to 13: nobody elected" was true of the Decree and misleading about the case. On that reading the petition still failed.

*Done:* the README table and the explorer now carry a "what the court did" line next to the rule's verdict.

**The model's Kano method is the lead judgment's.** Holding (7) compares the candidate's votes with "one-quarter of two-thirds of all the votes in Kano State".[^1] `partQuarter` in `Nigeria134/Rule.lean` does exactly this.

**Primary Kano figures exist.** Ground of appeal 3 gives NPN 243,423 votes in Kano, two-thirds of that as 162,282, and 203,460 as the quarter figure for two-thirds of Kano.[^1] Read as a quarter of two-thirds of the Kano vote, which is the only reading consistent with the other figures, the Kano total was about 1,220,760 and NPN's share 19.94%, matching the secondary table. *Done:* `Y1979.kano_total`, `kano_short_of_a_quarter`, `kano_enough_lead_method` and `kano_short_petitioner_method`.

**The petitioner's reading collapses into rounding up.** The petitioner, and Eso JSC, wanted NPN's own Kano votes scaled by two-thirds as well. Scaling both sides cancels out: the 13th State then needs a full quarter, which is the same as demanding 13 States. *Done:* a third reading, `TwoThirds.scaled`, and a theorem for every possible return, `scaled_eq_wholeUnits`. This is the writer's own analysis; the court did not put it this way. All this is to say that, arithmetically, the 12⅔ fight came down to one choice: whether the candidate's votes are scaled too. The opinions also turn on whether a "State" is a territory or a body of votes, and no theorem settles that.

**Eso JSC's summary uses 2 formulations.** Holding (2) speaks of "not less that 122/3 physical States", holding (4) of "at least thirteen States".[^1] If a physical State can only be counted whole, not less than 12⅔ of them is 13, and the 2 agree. The first formulation should still not be quoted alone.

**Transcription doubts.** The PDF renders 12⅔ as "122/3" and s.111 as "Section III". Lead holding (8) looks garbled. These are flagged, not built on.

## 2. What a senior counsel would still press

**Rounding under s.134 is open.** Two-thirds of 37 is 24⅔. In the decisions reviewed here, no court has had to decide whether that means 24 and a part, or 25. Section 3 below shows why: no winner has ever come close to the line. *Done:* the explorer labels rounding "open under s.134", and the FCT as a separate requirement "rejected, Supreme Court 2023".

**What "votes cast" means is unresolved.** The model uses valid votes. In 2023 Adamawa clears a quarter by about 96 votes, so the point is not academic. *Done:* for 2003 and 2015, where rejected ballots by State were found (INEC's own sheet for 2015; the one secondary table for 2003), `cast_changes_nothing` proves that counting them as votes cast changes no verdict. For 2019 only the national figure was found, so `robust_to_rejected` raises every unit total by 5%, more than the national rate. For 2023, where INEC's declaration gives 939,278 rejected against 24,025,940 valid (3.9%), the 4% theorem stands as the stated limit.

**Voided States were missing.** *Buhari v Obasanjo* (2005), as quoted in *Atiku*, holds that "The invalidation of election in any number of States does not affect the basis of the calculation of" the spread.[^3] *Done:* a `voided` flag on each unit (still counted, never passed), and a theorem for every possible return, `void_never_helps`. It concerns the spread only and holds national totals fixed; in reality voiding also removes votes, which could change who is highest. For 2003, 2015 and 2019 Lean also proves the winner survives the voiding of any single unit, with the FCT as one of the States. Version 1.0 had no answer to this at all; the downloaded sources do not say which State, if any, was voided in 2003, so none is named.

**The Constitution text is a consolidation.** The PLAC edition prints "at the election each of". The Gazette text has not been obtained. The README note stays until it is.

**s.134(4) as altered.** The second-election time limit is outside the model, and is stated as such.

**"Majority" in s.134(3)(b).** The project shows 3 readings and picks none. A reader will ask what the author thinks. A short paragraph in the first person of the essay should be added before publication.

## 3. Every election since 2003

The tracing answers one question: has the spread requirement ever decided a presidential election under the 1999 Constitution? From all indications, it has not.

| Election | Declared winner | Units with a quarter | Spare over 25 | Closest pass | Closest miss | State figures |
|---|---|---|---|---|---|---|
| 2003 | PDP | 32 of 37 | 7 | Yobe | Sokoto, about 14 votes short | 1 secondary table |
| 2007 | | | | | | none found |
| 2011 | PDP | 31 States (press report) | | | | INEC annexure not found |
| 2015 | APC | 27 of 37 | 2 | Ekiti | Imo | INEC's own sheet |
| 2019 | APC | 34 of 37 | 9 | Ebonyi, by about 943 votes | Rivers | Wikipedia, checked against ThisDay |
| 2023 | APC | 29 of 37 | 4 | Adamawa, by about 96 votes | Edo | 2 published tables, reconciled |

In every year that can be checked, the declared winner is deemed elected under all 3 ways of counting two-thirds, with the FCT as one of the States. Each of these is an answer-key theorem (`winner_elected`; for 2023, `apc_elected_oneOfTheStates`): an error in the data or the rule that changed the verdict would make the build fail. Only in 2023 does any reading change a verdict, and that reading was rejected by the Supreme Court. The tightest year by units was 2015, with 2 States to spare.

The Sokoto figure in 2003 deserves care. It rests on one secondary table, and a miss there changes nothing, since PDP passed in 32 units. It is reported because it is in the data. Nothing turns on it.

## 4. Still open

1. The author's own view on "majority" in s.134(3)(b).
2. The Gazette text of s.134(2)(b), to settle "each of".
3. The 2011 annexure (Annexure VIII(a) of INEC's report on the 2011 elections), if a complete copy can be found.
4. The first page of the *Atiku* report, for the citation.

[^1]: *Awolowo v Shagari* (SC.62/1979) [1979] NGSC 11, (1979) All NLR 105, NigeriaLII summary, pp 3-9 of the downloaded PDF.
[^2]: *Atiku v INEC (No 2)* [2023] 19 NWLR (Pt 1917), SC/CV/935/2023, PDF p 77 (Abba Aji JSC). The copy used does not show the report's first page.
[^3]: *Buhari v Obasanjo* (2005) 13 NWLR (Pt 941) 1, as quoted in *Atiku* (n 2), PDF p 77.
