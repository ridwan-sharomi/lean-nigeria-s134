# What each check covers, and what it does not

| Check | Covers | Does not cover |
|---|---|---|
| `lake build` | Every theorem follows from the model and the figures entered. No `sorry`, no added axioms, no `native_decide`. | Whether the model is a fair reading of the law, or the figures are true. |
| `tools/check_quotes.py` | Each quotation appears in the downloaded file, on the stated PDF page. Downloaded files match their hashes. | Whether that file is the authoritative text. Run locally only: the sources are not in the repository. |
| `tools/check_totals.py` | 2023 State figures add up to INEC's national and zonal totals for 4 parties, except the one known gap. | 2 wrong State figures in one zone that cancel out. The "others" column and therefore unit totals. |
| `tools/build_site.py` | A second implementation in Python agrees with Lean on 36 verdicts. | Errors common to both, such as a wrong idea of the rule. |
| `npn_states_match_petition` | The 1979 table gives the same 12 States as the petitioner's evidence. | The percentages themselves. 4 State rows do not add to 100%. |
| 3 clean builds | Same input gives the same theorems and the same explorer file. | Behaviour on a different Lean version. The version is pinned. |

The 2 elections are the only real returns tested. The general theorems cover every return, but only for the rule as modelled.
