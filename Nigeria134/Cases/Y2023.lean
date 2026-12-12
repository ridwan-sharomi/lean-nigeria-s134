import Nigeria134.Cases.Y2023Data

/-! # 2023

State figures are INEC's announcements as published, reconciled with INEC's
2023 report. One North West APC gap of 10,929 stays unresolved. -/

namespace Nigeria134.Y2023

theorem thirty_seven_units : election.units.length = 37 := by decide

theorem apc_highest : highest election .APC = true := by decide

/-- APC had a quarter in 29 States and not in the FCT. -/
theorem apc_twentyNine : election.units.countP (quarter .APC) = 29 := by decide

theorem apc_not_in_fct :
    (election.units.filter (·.isFCT)).all (quarter .APC) = false := by decide

/-- FCT as one of the States: APC is elected, however two-thirds is rounded. -/
theorem apc_elected_oneOfTheStates (m : TwoThirds) :
    deemedElected ⟨m, .oneOfTheStates⟩ election .APC = true := by cases m <;> decide

/-- FCT as one of the States: nobody else is elected. -/
theorem only_apc_oneOfTheStates (m : TwoThirds) :
    ∀ p ∈ election.candidates, p ≠ .APC →
      deemedElected ⟨m, .oneOfTheStates⟩ election p = false := by cases m <;> decide

/-- FCT as a separate requirement: nobody is elected on the first ballot. -/
theorem nobody_separateRequirement (m : TwoThirds) :
    ∀ p ∈ election.candidates,
      deemedElected ⟨m, .separateRequirement⟩ election p = false := by cases m <;> decide

/-! ### s.134(3)(b): who would have faced APC

If nobody is elected, the second candidate is the one with "a majority of votes
in the highest number of States". The answer depends on what "majority" means. -/

/-- More than half of the votes in a State: LP. -/
theorem second_candidate_moreThanHalf :
    secondCandidate .moreThanHalf election .APC = some .LP := by decide

/-- More votes than anyone, APC included: PDP. -/
theorem second_candidate_mostVotes :
    secondCandidate .mostVotes election .APC = some .PDP := by decide

/-- More votes than the other remaining candidates, APC set aside: PDP. -/
theorem second_candidate_mostOfRemaining :
    secondCandidate .mostOfRemaining election .APC = some .PDP := by decide

/-- The counts behind it. More than half: LP 8, PDP 4. Most votes of all: 12
each, so the higher national total (PDP) breaks the tie. Most among the
remaining candidates: PDP 22, LP 14. -/
theorem majority_counts :
    unitsLed .moreThanHalf election .APC .LP = 8 ∧
    unitsLed .moreThanHalf election .APC .PDP = 4 ∧
    unitsLed .mostVotes election .APC .LP = 12 ∧
    unitsLed .mostVotes election .APC .PDP = 12 ∧
    unitsLed .mostOfRemaining election .APC .LP = 14 ∧
    unitsLed .mostOfRemaining election .APC .PDP = 22 := by decide

/-- The same three answers if the FCT is not counted as a "State" here. -/
theorem second_candidate_without_fct :
    let states := { election with units := election.units.filter (fun t => !t.isFCT) }
    secondCandidate .moreThanHalf states .APC = some .LP ∧
    secondCandidate .mostVotes states .APC = some .PDP ∧
    secondCandidate .mostOfRemaining states .APC = some .PDP := by decide

/-! ### Two checks on the figures -/

/-- The election with the unresolved 10,929 taken off APC in *every* one of the
7 North West States at once. -/
def withGap : Return Party :=
  { election with units := election.units.map (fun t =>
      if t.name ∈ ["Jigawa", "Kaduna", "Kano", "Katsina", "Kebbi", "Sokoto", "Zamfara"] then
        { t with votes := fun q => if q = .APC then t.votes q - 10929 else t.votes q,
                 total := t.total - 10929 }
      else t) }

/-- No verdict on APC changes, under any of the six readings (3 roundings, 2 FCT rules). National totals
here are INEC's declared ones, so "highest" does not move. -/
theorem northWest_gap_changes_no_verdict (m : TwoThirds) (f : FCTRule) :
    deemedElected ⟨m, f⟩ withGap .APC = deemedElected ⟨m, f⟩ election .APC := by
  cases m <;> cases f <;> decide

/-- "Votes cast" may include rejected ballots, which we lack State by State.
Even if every unit's total were 4% higher (nationally rejected ballots are
939,278 against 24,025,940 valid: INEC's declaration, report PDF p 457), APC is still elected where the FCT counts as
one of the States. -/
theorem robust_to_four_percent_larger_totals (m : TwoThirds) :
    deemedElected ⟨m, .oneOfTheStates⟩
      { election with units := election.units.map (fun t =>
          { t with total := t.total + t.total * 4 / 100 }) } .APC = true := by cases m <;> decide

end Nigeria134.Y2023
