import Nigeria134.Cases.Y1979Data

/-! # 1979: Awolowo v Shagari

Shares by State come from a secondary table (see sources/SOURCES.md). -/

namespace Nigeria134.Y1979

theorem nineteen_states : election.units.length = 19 := by decide

theorem npn_highest : highest election .NPN = true := by decide

/-- NPN had a quarter in exactly 12 of the 19 States. -/
theorem npn_twelve : election.units.countP (quarter .NPN) = 12 := by decide

/-- The same 12 States that the petitioner named in evidence (Text.twelve). -/
theorem npn_states_match_petition :
    (election.units.filter (quarter .NPN)).map (·.name)
      = ["Bauchi", "Bendel", "Benue", "Borno", "Cross River", "Gongola", "Kaduna",
         "Kwara", "Niger", "Plateau", "Rivers", "Sokoto"] := by decide

/-! There was no FCT unit in 1979, so the FCT rule `f` makes no difference. -/

/-- Rounding up to 13 States: nobody is elected on the first ballot. -/
theorem nobody_wholeUnits (f : FCTRule) :
    ∀ p ∈ election.candidates,
      deemedElected ⟨.wholeUnits, f⟩ election p = false := by cases f <;> decide

/-- FEDECO's 12⅔ method: NPN is elected. -/
theorem npn_elected_fractional (f : FCTRule) :
    deemedElected ⟨.fractional, f⟩ election .NPN = true := by cases f <;> decide

/-- The thirteenth State that carries it is Kano (19.94%, against 16.67%). -/
theorem kano_is_the_thirteenth :
    (election.units.filter (fun t => partQuarter 2 .NPN t && !quarter .NPN t)).map (·.name)
      = ["Kano"] := by decide

/-! The second stage in 1979 was set by the Electoral Decree (s.34A(3)), not by
s.134(3) of the 1999 Constitution, so no run-off is modelled for this year. -/

end Nigeria134.Y1979
