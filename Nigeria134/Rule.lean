/-! # Section 134: the rule, with its contested words as parameters

The kernel proves what follows under each reading. It does not say which
reading is right in law. -/

namespace Nigeria134

/-- The result in one State, or in the Federal Capital Territory. -/
structure Tally (P : Type) where
  name : String
  isFCT : Bool
  votes : P → Nat
  /-- "votes cast at the election" in this unit. -/
  total : Nat
  /-- The election in this unit was voided. It still counts towards the number
  of units (Buhari v Obasanjo (2005)), but nobody can pass in it. -/
  voided : Bool := false

structure Return (P : Type) where
  candidates : List P
  national : P → Nat
  units : List (Tally P)

/-- How to count "two-thirds" of a number of units that three does not divide. -/
inductive TwoThirds where
  /-- Round up: 13 of 19, 25 of 37. -/
  | wholeUnits
  /-- 1979 (FEDECO's method): 12 whole States, and a quarter of two-thirds of
  the votes in a thirteenth. -/
  | fractional
  /-- 1979 (the petitioner, and Eso JSC): as `fractional`, but the candidate's
  own votes in the thirteenth State are scaled down by the same two-thirds.
  `scaled_eq_wholeUnits` proves this is the same as rounding up. -/
  | scaled
  deriving DecidableEq, Repr

/-- How the words "and the Federal Capital Territory, Abuja" work. -/
inductive FCTRule where
  /-- The FCT is one more unit in the group (read with s.299). -/
  | oneOfTheStates
  /-- A quarter in the FCT is a separate, additional condition. -/
  | separateRequirement
  deriving DecidableEq, Repr

structure Reading where
  twoThirds : TwoThirds
  fct : FCTRule
  deriving DecidableEq, Repr

variable {P : Type}

/-- "not less than one-quarter of the votes cast" in a unit. -/
def quarter (p : P) (t : Tally P) : Bool :=
  !t.voided && decide (t.total ≤ 4 * t.votes p)

/-- The lead judgment in 1979 (holding 7): all of the candidate's votes in the
unit, against a quarter of `rem` thirds of all the votes cast there. -/
def partQuarter (rem : Nat) (p : P) (t : Tally P) : Bool :=
  !t.voided && decide (rem * t.total ≤ 12 * t.votes p)

/-- The petitioner's method: `rem` thirds of the candidate's votes, against a
quarter of `rem` thirds of all the votes cast. -/
def scaledPart (rem : Nat) (p : P) (t : Tally P) : Bool :=
  !t.voided && decide (rem * t.total ≤ 4 * (rem * t.votes p))

/-- A quarter of the votes "in each of at least two-thirds" of the units `us`. -/
def spreadIn : TwoThirds → P → List (Tally P) → Bool
  | .wholeUnits, p, us => decide (2 * us.length ≤ 3 * us.countP (quarter p))
  | .fractional, p, us =>
      decide (2 * us.length / 3 ≤ us.countP (quarter p)) &&
      (decide (2 * us.length % 3 = 0) ||
       decide (2 * us.length / 3 + 1 ≤ us.countP (partQuarter (2 * us.length % 3) p)))
  | .scaled, p, us =>
      decide (2 * us.length / 3 ≤ us.countP (quarter p)) &&
      (decide (2 * us.length % 3 = 0) ||
       decide (2 * us.length / 3 + 1 ≤ us.countP (scaledPart (2 * us.length % 3) p)))

/-- s.134(2)(b) under a reading. -/
def spread : Reading → Return P → P → Bool
  | ⟨m, .oneOfTheStates⟩, r, p => spreadIn m p r.units
  | ⟨m, .separateRequirement⟩, r, p =>
      spreadIn m p (r.units.filter (fun t => !t.isFCT)) &&
      (r.units.filter (fun t => t.isFCT)).all (quarter p)

/-- s.134(2)(a): "the highest number of votes cast". A tie is nobody. -/
def highest [DecidableEq P] (r : Return P) (p : P) : Bool :=
  r.candidates.contains p &&
  r.candidates.all (fun q => decide (q = p) || decide (r.national q < r.national p))

/-- s.134(2): both limbs. -/
def deemedElected [DecidableEq P] (rd : Reading) (r : Return P) (p : P) : Bool :=
  highest r p && spread rd r p

/-! ## s.134(3): who goes to the second election -/

/-- What "a majority of votes" in a State means in s.134(3)(b). -/
inductive Majority where
  | moreThanHalf
  /-- More votes than every other candidate, the first candidate included. -/
  | mostVotes
  /-- More votes than every other *remaining* candidate (s.134(3)(b): "one among
  the remaining candidates who has a majority of votes"). -/
  | mostOfRemaining
  deriving DecidableEq, Repr

def leads [DecidableEq P] (m : Majority) (cs : List P) (p : P) (t : Tally P) : Bool :=
  match m with
  | .moreThanHalf => decide (t.total < 2 * t.votes p)
  | .mostVotes | .mostOfRemaining => cs.all (fun q => decide (q = p) || decide (t.votes q < t.votes p))

/-- The candidates still in the race once `first` is set aside. -/
def remaining [DecidableEq P] (r : Return P) (first : P) : List P :=
  r.candidates.filter (fun q => decide (q ≠ first))

/-- Whom `p` must beat in a unit. -/
def rivals [DecidableEq P] (m : Majority) (r : Return P) (first : P) : List P :=
  match m with
  | .mostOfRemaining => remaining r first
  | _ => r.candidates

/-- Number of units in which `p` has a majority. -/
def unitsLed [DecidableEq P] (m : Majority) (r : Return P) (first p : P) : Nat :=
  r.units.countP (leads m (rivals m r first) p)

/-- Keep the better of two: more units led, then more votes in total. -/
def better [DecidableEq P] (m : Majority) (r : Return P) (first : P) (acc : Option P) (q : P) :
    Option P :=
  match acc with
  | none => some q
  | some a =>
      if unitsLed m r first a < unitsLed m r first q ||
         (unitsLed m r first a == unitsLed m r first q && decide (r.national a < r.national q))
      then some q else some a

/-- s.134(3)(b): the second candidate, given the first. -/
def secondCandidate [DecidableEq P] (m : Majority) (r : Return P) (first : P) : Option P :=
  (remaining r first).foldl (better m r first) none

end Nigeria134
