"""Turn the downloaded result tables into data/results_2023.csv and results_1979.csv."""
import csv
import itertools
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).parent))
from html_tables import tables
from check_totals import ZONAL

ROOT = pathlib.Path(__file__).resolve().parent.parent
ZONES = {
    "NorthCentral": "Benue Kogi Kwara Nasarawa Niger Plateau FCT",
    "NorthEast": "Adamawa Bauchi Borno Gombe Taraba Yobe",
    "NorthWest": "Jigawa Kaduna Kano Katsina Kebbi Sokoto Zamfara",
    "SouthEast": "Abia Anambra Ebonyi Enugu Imo",
    "SouthSouth": "Akwa_Ibom Bayelsa Cross_River Delta Edo Rivers",
    "SouthWest": "Ekiti Lagos Ogun Ondo Osun Oyo",
}
ZONE_OF = {s.replace("_", " "): z for z, names in ZONES.items() for s in names.split()}


def num(s):
    return int(s.replace(",", ""))


def second_source():
    """APC, LP, NNPP, PDP by unit, from a second publication of INEC's announcement."""
    path = ROOT / "sources/thisday-2023/final-results.html"
    out = {}
    for r in tables(path)[0]:
        if len(r) != 5:
            continue
        name = {"Abuja(FCT)": "FCT", "Nassarawa": "Nasarawa"}.get(r[0].strip(), r[0].strip())
        if name in ZONE_OF:
            apc, lp, nnpp, pdp = (num(x.replace(" ", "")) for x in r[1:])
            out[name] = {"APC": apc, "PDP": pdp, "LP": lp, "NNPP": nnpp}
    return out


def reconcile(units, other):
    """Where a zone's rows miss INEC's zonal figure, take from the second source
    the fewest cells that make the zone agree exactly. Every change is logged."""
    log = []
    for zone, (apc, lp, nnpp, pdp) in ZONAL.items():
        for party, want in (("APC", apc), ("PDP", pdp), ("LP", lp), ("NNPP", nnpp)):
            names = sorted(n for n in units if ZONE_OF[n] == zone)
            gap = want - sum(units[n][party] for n in names)
            if gap == 0:
                continue
            diffs = [(n, other[n][party] - units[n][party]) for n in names
                     if other[n][party] != units[n][party]]
            for size in range(1, len(diffs) + 1):
                found = [c for c in itertools.combinations(diffs, size) if sum(d for _, d in c) == gap]
                if found:
                    break
            else:
                found = []
            if len(found) == 1:
                for name, d in found[0]:
                    log.append([name, party, units[name][party], units[name][party] + d,
                                f"second source matches INEC {zone} total"])
                    units[name][party] += d
            else:
                log.append([zone, party, "", "", f"UNRESOLVED: rows differ from INEC zone total by {-gap:+}"])
    return log


def build_2023():
    path = ROOT / "sources/wikipedia-2023/2023-presidential-election.html"
    table = next(t for t in tables(path) if t[0] and t[0][0] == "State" and "Total valid votes" in t[0])
    units, others = {}, {}
    for r in table:
        name = r[0].replace("F.C.T.", "FCT") if r else ""
        if name not in ZONE_OF:
            continue
        # State, then (votes, %, T.) for APC, PDP, LP, NNPP, then Others (votes, %), valid, turnout
        units[name] = {"APC": num(r[1]), "PDP": num(r[4]), "LP": num(r[7]), "NNPP": num(r[10])}
        others[name] = num(r[13])
    log = reconcile(units, second_source())
    with open(ROOT / "data/results_2023.csv", "w", newline="", encoding="utf-8") as f:
        w = csv.writer(f, lineterminator="\n")
        w.writerow(["unit", "zone", "APC", "PDP", "LP", "NNPP", "others", "total"])
        for n in sorted(units):
            u = units[n]
            w.writerow([n, ZONE_OF[n], u["APC"], u["PDP"], u["LP"], u["NNPP"], others[n],
                        sum(u.values()) + others[n]])
    with open(ROOT / "data/corrections.csv", "w", newline="", encoding="utf-8") as f:
        w = csv.writer(f, lineterminator="\n")
        w.writerow(["unit_or_zone", "party", "first_source", "used", "reason"])
        w.writerows(log)
    return len(units)


def build_1979():
    path = ROOT / "sources/wikipedia-1979/1979-presidential-election.html"
    table = next(t for t in tables(path) if t[0][:2] == ["State", "Ibrahim %"])
    rows = []
    for r in table[1:]:
        if len(r) != 6:
            continue
        # columns: State, Ibrahim, Awolowo, Shagari, Kano, Azikiwe -> basis points by party
        bp = [round(float(x) * 100) for x in r[1:]]
        rows.append([r[0], bp[2], bp[1], bp[4], bp[3], bp[0]])
    with open(ROOT / "data/results_1979.csv", "w", newline="", encoding="utf-8") as f:
        w = csv.writer(f, lineterminator="\n")
        w.writerow(["unit", "NPN_bp", "UPN_bp", "NPP_bp", "PRP_bp", "GNPP_bp"])
        w.writerows(rows)
    return len(rows)


def write_year(year, parties, units, rejected=None, note_rows=()):
    """units: {name: {party: votes, ..., "others": n, "total": valid}}."""
    cols = ["unit", "zone"] + parties + ["others", "total"] + (["rejected"] if rejected else [])
    with open(ROOT / f"data/results_{year}.csv", "w", newline="", encoding="utf-8") as f:
        w = csv.writer(f, lineterminator="\n")
        w.writerow(cols)
        for n in sorted(units):
            u = units[n]
            w.writerow([n, ZONE_OF[n]] + [u[p] for p in parties] + [u["others"], u["total"]]
                       + ([rejected[n]] if rejected else []))
    return len(units)


def wiki_rows(year, first_cell):
    path = next((ROOT / f"sources/wikipedia-{year}").glob("*.html"))
    table = next(t for t in tables(path) if t and t[0] and t[0][0] == first_cell and len(t) > 30)
    for r in table:
        name = r[0].replace("F.C.T.", "FCT") if r else ""
        if name in ZONE_OF:
            yield name, r


def build_2003():
    """Electoral Geography 2.0 via Wikipedia: Obasanjo (PDP), Buhari (ANPP), Ojukwu (APGA)."""
    units, rejected = {}, {}
    for name, r in wiki_rows(2003, "State"):
        pdp, anpp, apga, others, valid, invalid = (num(r[i]) for i in (1, 3, 5, 7, 9, 11))
        assert pdp + anpp + apga + others == valid, name
        units[name] = {"PDP": pdp, "ANPP": anpp, "APGA": apga, "others": others, "total": valid}
        rejected[name] = invalid
    return write_year(2003, ["PDP", "ANPP", "APGA"], units, rejected)


def build_2015():
    """INEC's own summary sheet (transcribed) for APC, PDP, valid and rejected.
    The transcription is checked against Wikipedia's all-candidate table here."""
    ins = {r["unit"]: r for r in csv.DictReader(open(ROOT / "data/inec2015_transcription.csv", encoding="utf-8"))}
    units, rejected = {}, {}
    for name, r in wiki_rows(2015, "State"):
        votes = [num(x) for x in r[1:15]]
        t = ins[name]
        apc, pdp, valid = int(t["APC"]), int(t["PDP"]), int(t["valid"])
        assert (votes[0], votes[1]) == (apc, pdp), (name, votes[:2], apc, pdp)
        assert sum(votes) == valid, (name, sum(votes), valid)
        assert valid + int(t["rejected"]) == int(t["cast"]), name
        units[name] = {"APC": apc, "PDP": pdp, "others": valid - apc - pdp, "total": valid}
        rejected[name] = int(t["rejected"])
    tot = ins["TOTAL"]
    for k in ("APC", "PDP", "valid", "rejected", "cast"):
        col = "total" if k == "valid" else k
        got = (sum(u[col] for u in units.values()) if k in ("APC", "PDP", "valid")
               else sum(rejected.values()) if k == "rejected"
               else sum(u["total"] for u in units.values()) + sum(rejected.values()))
        assert got == int(tot[k]), (k, got, tot[k])
    return write_year(2015, ["APC", "PDP"], units, rejected)


def build_2019():
    """Wikipedia (BBC, ThisDay, Vanguard); APC and PDP checked against ThisDay's table
    of INEC's announcement. Differences are logged, not silently resolved."""
    path = ROOT / "sources/thisday-2019/live-updates.html"
    td = {}
    for r in tables(path)[3][1:]:
        name = {"Fct": "FCT"}.get(r[0].title(), r[0].title()) if r else ""
        if name in ZONE_OF:
            td[name] = (num(r[1].replace(" ", "")), num(r[2].replace(" ", "")))
    units, log = {}, []
    for name, r in wiki_rows(2019, "State"):
        apc, pdp, total = num(r[1]), num(r[4]), num(r[17])
        if td.get(name) != (apc, pdp):
            log.append([name, td.get(name), (apc, pdp)])
        units[name] = {"APC": apc, "PDP": pdp, "others": total - apc - pdp, "total": total}
    with open(ROOT / "data/disagreements_2019.csv", "w", newline="", encoding="utf-8") as f:
        w = csv.writer(f, lineterminator="\n")
        w.writerow(["unit", "thisday_APC_PDP", "wikipedia_APC_PDP"])
        w.writerows(log)
    return write_year(2019, ["APC", "PDP"], units)


if __name__ == "__main__":
    print("2023 units:", build_2023())
    print("1979 units:", build_1979())
    print("2003 units:", build_2003())
    print("2015 units:", build_2015())
    print("2019 units:", build_2019())
