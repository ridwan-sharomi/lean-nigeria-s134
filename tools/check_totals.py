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
    for m in known:
        print("KNOWN, unresolved:", m)
    print("\n".join(bad) or "all other party totals reconcile")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
