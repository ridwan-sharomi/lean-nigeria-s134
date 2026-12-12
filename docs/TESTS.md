# What each check covers, and what it does not

| Check | Covers | Does not cover |
|---|---|---|
| `lake build` | Every theorem follows from the model and the figures entered. No `sorry`, no added axioms, no `native_decide`. | Whether the model is a fair reading of the law, or the figures are true. |
| `tools/check_quotes.py` | Each quotation appears in the downloaded file, on the stated PDF page. Downloaded files match their hashes. | Whether that file is the authoritative text. Run locally only: the sources are not in the repository. |
| `tools/check_totals.py` | 2023 State figures add up to INEC's national and zonal totals for 4 parties, except the one known gap. 2015 and 2019 add up to INEC's national totals; 2003 to its source table's own totals. | 2 wrong State figures in one zone that cancel out. The "others" column and therefore unit totals. |
| `tools/build_site.py` | A second implementation in Python agrees with Lean on 96 verdicts (5 elections, 3 roundings, 2 FCT readings). The petitioner's reading is written out as argued in Python, so it also checks `scaled_eq_wholeUnits` on real data. | Errors common to both, such as a wrong idea of the rule. |
| `npn_states_match_petition` | The 1979 table gives the same 12 States as the petitioner's evidence. | The percentages themselves. 4 State rows do not add to 100%. |
| `build_data.py` (2015) | Every APC and PDP cell of the INEC transcription equals the second table; each State's valid plus rejected equals cast; the columns add to INEC's printed totals. | A misreading of the scan copied identically into the second table. |
| `winner_elected` (2003, 2015, 2019) | The declared winner is deemed elected on the court's reading. | Whether the winner was lawfully declared on other grounds. |
| `kano_total` and the Kano theorems (1979) | The judgment's own Kano figures agree with each other and with the lead judgment's method. | The figures in the full judgment, which was not obtained. |
| 3 clean builds | Same input gives the same theorems and the same explorer file. | Behaviour on a different Lean version. The version is pinned. |

5 elections are tested on real returns: 1979, 2003, 2015, 2019 and 2023. The general theorems cover every return, but only for the rule as modelled.
