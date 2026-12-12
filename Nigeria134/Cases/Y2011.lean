import Nigeria134.Theorems

/-! # 2011

No State by State figures could be downloaded. INEC's report on the 2011
elections refers to an annexure of presidential results, but the copy
downloaded does not contain it. A press report of INEC's declaration says the
PDP candidate had at least 25% in 31 States (sources/usafrica-2011). Read as 31
of the 37 units, that settles the spread on any rounding, for any return: -/

namespace Nigeria134.Y2011

/-- Any return with 37 units, in which a candidate has a quarter in 31 of them,
meets the spread with the FCT as one of the States, however two-thirds is
counted. Whether the FCT was among the 31 is not known, so the separate-FCT
reading is left open for 2011. -/
theorem thirty_one_is_enough {P : Type} [DecidableEq P] (r : Return P) (p : P) (m : TwoThirds)
    (h37 : r.units.length = 37) (h31 : r.units.countP (quarter p) = 31) :
    spread ⟨m, .oneOfTheStates⟩ r p = true :=
  spread_of_count m r p (by omega)

/-- If the press figure counted States only, the 31 States still clear the bar
with or without the FCT among them. -/
theorem thirty_one_states_is_enough {P : Type} [DecidableEq P] (r : Return P) (p : P) (m : TwoThirds)
    (h37 : r.units.length = 37) (h31 : 31 ≤ r.units.countP (quarter p)) :
    spread ⟨m, .oneOfTheStates⟩ r p = true :=
  spread_of_count m r p (by omega)

end Nigeria134.Y2011
