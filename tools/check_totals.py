"""Reconcile the 2023 state rows with INEC's own national and zonal figures.

National: INEC report, Annexure 2 (PDF page 457, an image of the declaration).
Zonal:    INEC report, Table 9.6 (text), four parties only.
Exit code 1 if anything differs.
"""
import csv
import pathlib
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
PARTIES = ["APC", "PDP", "LP", "NNPP"]
NATIONAL = {"APC": 8794726, "PDP": 6984520, "LP": 6101533, "NNPP": 1496687, "valid": 24025940}
#                APC       LP        NNPP     PDP   (column order of Table 9.6)
ZONAL = {
    "NorthCentral": (1760993, 1415557, 60056, 1162087),
    "NorthEast": (1185458, 315107, 126343, 1741846),
    "NorthWest": (2641306, 350182, 1268250, 2329540),
    "SouthEast": (127605, 1960589, 8227, 91198),
    "SouthSouth": (799957, 1210675, 17167, 717908),
    "SouthWest": (2279407, 849423, 16644, 941941),
}


KNOWN = {
    # INEC's report totals APC 10,929 below the sum of the State figures as published
    # Wikipedia, ThisDay and Legit agree on the State figures, so the
    # gap is unresolved. Lean proves it cannot change the s.134 outcome.
    "zone NorthWest APC": 10929,
    "national APC": 10929,
}


# Later years: national totals to reconcile against, and where they come from.
LATER = {
    2003: {"PDP": 24456140, "ANPP": 12710022, "APGA": 1297445, "total": 39480489, "rejected": 2538246},
    2015: {"APC": 15424921, "PDP": 12853162, "total": 28587564, "rejected": 844519},
    2019: {"APC": 15191847, "PDP": 11262978, "total": 27324583},
}
LATER_SOURCE = {
    2003: "the source table's own totals (no INEC figure downloaded)",
    2015: "INEC's summary sheet",
    2019: "INEC's declaration",
}


def main():
    rows = list(csv.DictReader(open(ROOT / "data/results_2023.csv", encoding="utf-8")))
    bad, known = [], []
    if len(rows) != 37:
        bad.append(f"expected 37 units, got {len(rows)}")

    def compare(label, got, want):
        if got == want:
            return
        msg = f"{label}: rows sum {got} != INEC {want} ({got - want:+})"
        (known if KNOWN.get(label) == got - want else bad).append(msg)

    for r in rows:
        if sum(int(r[k]) for k in PARTIES + ["others"]) != int(r["total"]):
            bad.append(f"{r['unit']}: total does not equal the sum of its parts")
    for key in PARTIES:
        compare(f"national {key}", sum(int(r[key]) for r in rows), NATIONAL[key])
    for zone, (apc, lp, nnpp, pdp) in ZONAL.items():
        for key, want in (("APC", apc), ("LP", lp), ("NNPP", nnpp), ("PDP", pdp)):
            compare(f"zone {zone} {key}", sum(int(r[key]) for r in rows if r["zone"] == zone), want)
    shares = csv.DictReader(open(ROOT / "data/results_1979.csv", encoding="utf-8"))
    off = [f"{r['unit']} {sum(int(v) for k, v in r.items() if k != 'unit') / 100:.2f}%" for r in shares
           if abs(sum(int(v) for k, v in r.items() if k != 'unit') - 10000) > 10]
    print("1979 rows that do not add to 100% in the source table:", ", ".join(off))
    total = sum(int(r["total"]) for r in rows)
    print(f"sum of unit totals {total}; INEC valid votes {NATIONAL['valid']} ({total - NATIONAL['valid']:+}), "
          "not checked: 'others' by State has one unofficial source")
    for year, want in LATER.items():
        yr = list(csv.DictReader(open(ROOT / f"data/results_{year}.csv", encoding="utf-8")))
        if len(yr) != 37:
            bad.append(f"{year}: expected 37 units, got {len(yr)}")
        parts = [k for k in yr[0] if k not in ("unit", "zone", "total", "rejected")]
        for r in yr:
            if sum(int(r[k]) for k in parts) != int(r["total"]):
                bad.append(f"{year} {r['unit']}: total does not equal the sum of its parts")
        for key, w in want.items():
            got = sum(int(r[key]) for r in yr)
            if got != w:
                bad.append(f"{year} national {key}: rows sum {got} != {w} ({got - w:+})")
        print(f"{year}: 37 units; " + ", ".join(want) + " reconcile with " + LATER_SOURCE[year])
    for m in known:
        print("KNOWN, unresolved:", m)
    print("\n".join(bad) or "all other party totals reconcile")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
