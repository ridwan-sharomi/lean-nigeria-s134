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

/-- The most votes in a State: PDP. -/
theorem second_candidate_mostVotes :
    secondCandidate .mostVotes election .APC = some .PDP := by decide

/-- The counts behind it. LP has more than half in 8 units and PDP in 4. On
"most votes" each leads 12, so the higher national total (PDP) breaks the tie. -/
theorem majority_counts :
    unitsLed .moreThanHalf election .LP = 8 ∧ unitsLed .moreThanHalf election .PDP = 4 ∧
    unitsLed .mostVotes election .LP = 12 ∧ unitsLed .mostVotes election .PDP = 12 := by decide

/-- The split stays if the FCT is not counted as a "State" for this purpose. -/
theorem second_candidate_without_fct :
    let states := { election with units := election.units.filter (fun t => !t.isFCT) }
    secondCandidate .moreThanHalf states .APC = some .LP ∧
    secondCandidate .mostVotes states .APC = some .PDP := by decide

/-- The unresolved 10,929 gap: take it off APC in any one North West State and
APC still passes. -/
theorem northWest_gap_is_immaterial :
    ∀ s ∈ ["Jigawa", "Kaduna", "Kano", "Katsina", "Kebbi", "Sokoto", "Zamfara"],
      spread ⟨.wholeUnits, .oneOfTheStates⟩
        { election with units := election.units.map (fun t =>
            if t.name = s then
              { t with votes := fun q => if q = .APC then t.votes q - 10929 else t.votes q,
                       total := t.total - 10929 }
            else t) } .APC = true := by decide

/-- "Votes cast" may include rejected ballots, which we lack State by State.
Even if every unit's total were 4% higher (nationally rejected ballots are
939,278 against 24,025,940 valid), APC still passes. -/
theorem robust_to_four_percent_larger_totals :
    spread ⟨.wholeUnits, .oneOfTheStates⟩
      { election with units := election.units.map (fun t =>
          { t with total := t.total + t.total * 4 / 100 }) } .APC = true := by decide

end Nigeria134.Y2023
