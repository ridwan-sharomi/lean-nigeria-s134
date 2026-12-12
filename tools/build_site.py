"""Build site/index.html from what Lean computes, and cross-check it in Python.

The Python rule below is a second, independent implementation. If it ever
disagrees with Lean, the build fails.
"""
import csv
import json
import os
import pathlib
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
SOURCES = {
    "2023": ("https://en.wikipedia.org/wiki/2023_Nigerian_presidential_election",
             "State rows: published tables of INEC's announcements, reconciled with INEC's 2023 report (see data/corrections.csv)."),
    "2003": ("https://en.wikipedia.org/wiki/2003_Nigerian_presidential_election",
             "State rows: one secondary table (Electoral Geography 2.0, via Wikipedia). No INEC document was found to check it."),
    "2015": ("https://web.archive.org/web/20190122012836/http://www.inecnigeria.org/wp-content/uploads/2015/04/summary-of-results.pdf",
             "State rows: INEC's own summary sheet (archived), transcribed and checked line by line against a second table and INEC's printed totals."),
    "2019": ("https://en.wikipedia.org/wiki/2019_Nigerian_presidential_election",
             "State rows: Wikipedia (BBC, ThisDay, Vanguard), checked against ThisDay's table of INEC's announcement. National totals match INEC's declaration."),
    "1979": ("https://en.wikipedia.org/wiki/1979_Nigerian_presidential_election",
             "Shares only, from a secondary table that cites Oyediran. National totals are from the same page."),
}

SECOND_SOURCE = ("https://www.thisdaylive.com/2023/03/01/"
                 "live-updates-final-results-of-2023-presidential-election-as-declared-by-inec-2/")
INEC_REPORT = "https://thenigerialawyer.com/wp-content/uploads/2024/02/INEC-REPORT-2023.pdf"
OFFICIAL = {
    "2023": ("INEC, Report of the 2023 General Election (copy)", INEC_REPORT),
    "2015": ("INEC, summary of the 2015 presidential results (archived)",
             "https://web.archive.org/web/20190122012836/http://www.inecnigeria.org/wp-content/uploads/2015/04/summary-of-results.pdf"),
    "2019": ("INEC, declaration of the 2019 presidential result (archived)",
             "https://web.archive.org/web/20260312001430/https://www.inecnigeria.org/wp-content/uploads/2019/03/2019-GE-PRESIDENTIAL-ELECTION-RESULTS.pdf"),
}


def lean_output():
    exe = pathlib.Path(os.path.expanduser("~")) / ".elan/bin/lake.exe"
    lake = str(exe) if exe.exists() else "lake"
    r = subprocess.run([lake, "env", "lean", "Export.lean"], cwd=ROOT, capture_output=True, text=True,
                       encoding="utf-8", check=True)
    return [line.split("\t") for line in r.stdout.splitlines() if "\t" in line]


def spread_py(m, f, rows):
    def spread_in(rs):
        n = len(rs)
        full = sum(4 * r["votes"] >= r["total"] for r in rs)
        if m == "wholeUnits":
            return 3 * full >= 2 * n
        whole, rem = divmod(2 * n, 3)
        if m == "scaled":   # the petitioner's arithmetic, written out as argued
            part = sum(4 * (rem * r["votes"]) >= rem * r["total"] for r in rs)
        else:
            part = sum(12 * r["votes"] >= rem * r["total"] for r in rs)
        return full >= whole and (rem == 0 or part >= whole + 1)

    if f == "oneOfTheStates":
        return spread_in(rows)
    return spread_in([r for r in rows if not r["fct"]]) and all(
        4 * r["votes"] >= r["total"] for r in rows if r["fct"])


def main():
    data, mismatches, checked = {}, [], 0
    for line in lean_output():
        kind, year = line[0], line[1]
        y = data.setdefault(year, {"cands": {}, "second": {}})
        if kind == "second":
            y["second"][line[2]] = line[4]
            y["first"] = line[3]
            continue
        if kind == "national":
            y["cands"][line[2]] = {"code": line[2], "national": int(line[3]), "highest": line[4] == "true",
                                   "verdicts": {}, "rows": []}
        elif kind == "verdict":
            y["cands"][line[4]]["verdicts"][line[2] + "|" + line[3]] = {
                "spread": line[5] == "true", "elected": line[6] == "true"}
        elif kind == "unit":
            y["cands"][line[4]]["rows"].append({
                "name": line[2], "fct": line[3] == "true", "votes": int(line[5]), "total": int(line[6]),
                "quarter": line[7] == "true", "part": line[8] == "true"})
    for year, y in data.items():
        top = max(c["national"] for c in y["cands"].values())
        for c in y["cands"].values():
            for key, v in c["verdicts"].items():
                m, f = key.split("|")
                sp = spread_py(m, f, c["rows"])
                hi = c["national"] == top
                checked += 1
                if sp != v["spread"] or (sp and hi) != v["elected"]:
                    mismatches.append((year, c["code"], key, v, sp, hi))
    if mismatches:
        print("Lean and Python disagree:", mismatches)
        return 1
    quote = next(q for q in json.loads((ROOT / "data/quotes.json").read_text(encoding="utf-8"))
                 if q["id"] == "s134_2b")
    rows = list(csv.DictReader(open(ROOT / "data/corrections.csv", encoding="utf-8")))
    corrected = {(r["unit_or_zone"], r["party"]) for r in rows if r["used"]}
    for year, y in data.items():
        for c in y["cands"].values():
            for r in c["rows"]:
                swapped = year == "2023" and (r["name"], c["code"]) in corrected
                r["source"] = SECOND_SOURCE if swapped else SOURCES[year][0]
    out = {"quote": {"text": quote["text"], "page": quote["page"],
                     "url": f"https://faolex.fao.org/docs/pdf/nig164561.pdf#page={quote['page']}"}}
    for year, y in data.items():
        cands = sorted(y["cands"].values(), key=lambda c: -c["national"])
        out[year] = {"candidates": cands, "units": len(cands[0]["rows"]), "second": y["second"],
                     "first": y.get("first"), "note": SOURCES[year][1],
                     "official": OFFICIAL.get(year)}
    summary = []
    for year in sorted(out):
        if not year.isdigit():
            continue
        d = out[year]
        win = next((c for c in d["candidates"] if c["verdicts"]["wholeUnits|oneOfTheStates"]["elected"]
                    or c["verdicts"]["fractional|oneOfTheStates"]["elected"]), d["candidates"][0])
        passed = sum(r["quarter"] for r in win["rows"])
        summary.append({"year": year, "party": win["code"], "passed": passed, "units": d["units"],
                        "fct": next((r["quarter"] for r in win["rows"] if r["fct"]), None),
                        "verdicts": {k: v["elected"] for k, v in win["verdicts"].items()}})
    out["summary"] = summary
    page = (ROOT / "site/template.html").read_text(encoding="utf-8")
    blob = json.dumps(out, sort_keys=True, separators=(",", ":")).replace("</", "<\\/")
    (ROOT / "site/index.html").write_text(page.replace("/*DATA*/null", blob), encoding="utf-8", newline="\n")
    print(f"site/index.html built; {checked} verdicts agree between Lean and Python")
    return 0


if __name__ == "__main__":
    sys.exit(main())
