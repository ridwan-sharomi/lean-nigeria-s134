import Nigeria134

/-! Prints what Lean computes, for tools/build_site.py. Run: lake env lean Export.lean -/

open Nigeria134

def readings : List (String × String × Reading) :=
  [("wholeUnits", "oneOfTheStates", ⟨.wholeUnits, .oneOfTheStates⟩),
   ("fractional", "oneOfTheStates", ⟨.fractional, .oneOfTheStates⟩),
   ("wholeUnits", "separateRequirement", ⟨.wholeUnits, .separateRequirement⟩),
   ("fractional", "separateRequirement", ⟨.fractional, .separateRequirement⟩),
   ("scaled", "oneOfTheStates", ⟨.scaled, .oneOfTheStates⟩),
   ("scaled", "separateRequirement", ⟨.scaled, .separateRequirement⟩)]

def line (xs : List String) : IO Unit := IO.println ("\t".intercalate xs)

def export_ {P : Type} [DecidableEq P] [Repr P] (year : String) (r : Return P)
    (runoff : Bool) : IO Unit := do
  let code (p : P) : String := (((reprStr p).splitOn ".").getLast!)
  for p in r.candidates do
    line ["national", year, code p, toString (r.national p), toString (highest r p)]
    for (m, f, rd) in readings do
      line ["verdict", year, m, f, code p, toString (spread rd r p), toString (deemedElected rd r p)]
    for t in r.units do
      line ["unit", year, t.name, toString t.isFCT, code p, toString (t.votes p), toString t.total,
            toString (quarter p t), toString (partQuarter (2 * r.units.length % 3) p t)]
  let first := r.candidates.find? (highest r)
  for (name, m) in [("moreThanHalf", Majority.moreThanHalf), ("mostVotes", Majority.mostVotes),
      ("mostOfRemaining", Majority.mostOfRemaining)] do
    match (if runoff then first else none) with
    | some a => line ["second", year, name, code a, ((secondCandidate m r a).map code).getD "none"]
    | none => pure ()

-- 1979 had its own second stage (Decree s.34A(3)), so no s.134(3) run-off.
#eval export_ "1979" Y1979.election false
#eval export_ "2003" Y2003.election true
#eval export_ "2015" Y2015.election true
#eval export_ "2019" Y2019.election true
#eval export_ "2023" Y2023.election true
