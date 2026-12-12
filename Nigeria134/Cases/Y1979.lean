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

/-- The petitioner's method (scaling NPN's own Kano votes too) gives the same
answer as rounding up to 13: nobody is elected. -/
theorem nobody_scaled (f : FCTRule) :
    ∀ p ∈ election.candidates, deemedElected ⟨.scaled, f⟩ election p = false := by
  cases f <;> decide

/-! ### Kano from the judgment itself

Ground of appeal 3 (Text.kano_figures): NPN had 243,423 votes in Kano, and a
quarter of two-thirds of all the Kano votes was 203,460. Read as a quarter of two-thirds of the
Kano vote (the only reading consistent with 19.94%), the Kano total was about
203,460 × 4 × 3 / 2 = 1,220,760. -/

def kano : Tally Party :=
  { name := "Kano (judgment figures)", isFCT := false, total := 1220760,
    votes := fun | .NPN => 243423 | _ => 0 }

theorem kano_total : 2 * kano.total = 3 * (4 * 203460) := by decide

/-- 19.94%: short of a quarter. -/
theorem kano_short_of_a_quarter : quarter .NPN kano = false := by decide

/-- The lead judgment's method (holding 7): enough. -/
theorem kano_enough_lead_method : partQuarter 2 .NPN kano = true := by decide

/-- The petitioner's method (162,282 against 203,460): not enough. -/
theorem kano_short_petitioner_method : scaledPart 2 .NPN kano = false := by decide

/-! The second stage in 1979 was set by the Electoral Decree (s.34A(3)), not by
s.134(3) of the 1999 Constitution, so no run-off is modelled for this year. -/

end Nigeria134.Y1979
