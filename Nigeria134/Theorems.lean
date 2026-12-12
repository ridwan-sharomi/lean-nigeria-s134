import Nigeria134.Rule

/-! # Theorems that hold for every possible return -/

set_option linter.unusedSectionVars false

namespace Nigeria134

variable {P : Type}

/-- 1. Under any reading, at most one candidate is deemed elected. -/
theorem at_most_one [DecidableEq P] (rd : Reading) (r : Return P) (p q : P)
    (hp : deemedElected rd r p = true) (hq : deemedElected rd r q = true) : p = q := by
  simp only [deemedElected, highest, Bool.and_eq_true, List.all_eq_true,
    Bool.or_eq_true, decide_eq_true_eq, List.contains_iff_mem] at hp hq
  obtain ⟨⟨hpm, hp⟩, _⟩ := hp
  obtain ⟨⟨hqm, hq⟩, _⟩ := hq
  rcases hp q hqm with h | h
  · exact h.symm
  · rcases hq p hpm with h' | h'
    · exact h'
    · omega

/-! ## 2. Stricter readings imply looser ones -/

/-- Rounding up is never easier than the 1979 fraction. -/
theorem wholeUnits_implies_fractional_in (p : P) (us : List (Tally P))
    (h : spreadIn .wholeUnits p us = true) : spreadIn .fractional p us = true := by
  simp only [spreadIn, decide_eq_true_eq, Bool.and_eq_true, Bool.or_eq_true] at h ⊢
  have hm : us.countP (quarter p) ≤ us.countP (partQuarter (2 * us.length % 3) p) := by
    apply List.countP_mono_left
    intro t _ ht
    simp only [quarter, partQuarter, Bool.and_eq_true, decide_eq_true_eq] at ht ⊢
    have h3 : 2 * us.length % 3 ≤ 3 := by omega
    have := Nat.mul_le_mul_right t.total h3
    exact ⟨ht.1, by omega⟩
  refine ⟨by omega, ?_⟩
  by_cases h0 : 2 * us.length % 3 = 0
  · exact Or.inl h0
  · exact Or.inr (by omega)

/-! ## 2a. The petitioner's 1979 method is just rounding up

Scaling the candidate's own votes by two-thirds as well as the total cancels
the fraction out: the thirteenth State then needs a full quarter. -/

theorem scaledPart_eq_quarter (rem : Nat) (hr : 0 < rem) (p : P) (t : Tally P) :
    scaledPart rem p t = quarter p t := by
  simp only [scaledPart, quarter]
  congr 1
  apply decide_eq_decide.mpr
  rw [Nat.mul_left_comm]
  exact Nat.mul_le_mul_left_iff hr

theorem scaled_eq_wholeUnits (p : P) (us : List (Tally P)) :
    spreadIn .scaled p us = spreadIn .wholeUnits p us := by
  have hc : 0 < 2 * us.length % 3 →
      us.countP (scaledPart (2 * us.length % 3) p) = us.countP (quarter p) := fun hr =>
    List.countP_congr (fun t _ => by rw [scaledPart_eq_quarter _ hr])
  rw [Bool.eq_iff_iff]
  simp only [spreadIn, Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq]
  by_cases h0 : 2 * us.length % 3 = 0
  · constructor
    · rintro ⟨h1, _⟩; omega
    · intro h; exact ⟨by omega, Or.inl h0⟩
  · rw [hc (by omega)]
    constructor
    · rintro ⟨h1, h2 | h2⟩ <;> omega
    · intro h; exact ⟨by omega, Or.inr (by omega)⟩

theorem wholeUnits_implies_fractional (f : FCTRule) (r : Return P) (p : P)
    (h : spread ⟨.wholeUnits, f⟩ r p = true) : spread ⟨.fractional, f⟩ r p = true := by
  cases f
  · exact wholeUnits_implies_fractional_in p _ h
  · simp only [spread, Bool.and_eq_true] at h ⊢
    exact ⟨wholeUnits_implies_fractional_in p _ h.1, h.2⟩

theorem split_fct (q : Tally P → Bool) (us : List (Tally P)) :
    us.countP q = (us.filter (fun t => !t.isFCT)).countP q
      + (us.filter (fun t => t.isFCT)).countP q ∧
    us.length = (us.filter (fun t => !t.isFCT)).length
      + (us.filter (fun t => t.isFCT)).length := by
  induction us with
  | nil => simp
  | cons t ts ih =>
      obtain ⟨h1, h2⟩ := ih
      cases h : t.isFCT <;> simp [h, List.countP_cons] <;> omega

/-- Demanding the FCT separately is never easier than counting it as a State
(with two-thirds rounded up). -/
theorem separate_implies_oneOfTheStates (r : Return P) (p : P)
    (h : spread ⟨.wholeUnits, .separateRequirement⟩ r p = true) :
    spread ⟨.wholeUnits, .oneOfTheStates⟩ r p = true := by
  simp only [spread, spreadIn, Bool.and_eq_true, decide_eq_true_eq] at h ⊢
  obtain ⟨hs, hf⟩ := h
  have hall : (r.units.filter (fun t => t.isFCT)).countP (quarter p)
      = (r.units.filter (fun t => t.isFCT)).length := by
    rw [List.countP_eq_length]
    exact List.all_eq_true.mp hf
  have := split_fct (quarter p) r.units
  omega

/-! ## 3. More votes never cost a winner the office -/

/-- `d` more votes for `p` in one unit (so `d` more votes cast there). -/
def bump [DecidableEq P] (p : P) (d : Nat) (t : Tally P) : Tally P :=
  { t with votes := fun q => if q = p then t.votes q + d else t.votes q, total := t.total + d }

/-- `p` gains `δ t` votes in each unit and `n` votes nationally. -/
def gain [DecidableEq P] (p : P) (δ : Tally P → Nat) (n : Nat) (r : Return P) : Return P :=
  { r with
    national := fun q => if q = p then r.national q + n else r.national q,
    units := r.units.map (fun t => bump p (δ t) t) }

variable [DecidableEq P]

theorem quarter_bump (p : P) (d : Nat) (t : Tally P) (h : quarter p t = true) :
    quarter p (bump p d t) = true := by
  simp only [quarter, bump, Bool.and_eq_true, decide_eq_true_eq, ite_eq_left] at h ⊢
  exact ⟨h.1, by omega⟩

theorem partQuarter_bump (rem : Nat) (hr : rem ≤ 2) (p : P) (d : Nat) (t : Tally P)
    (h : partQuarter rem p t = true) : partQuarter rem p (bump p d t) = true := by
  simp only [partQuarter, bump, Bool.and_eq_true, decide_eq_true_eq, ite_eq_left] at h ⊢
  have := Nat.mul_le_mul_right d hr
  rw [Nat.mul_add]
  exact ⟨h.1, by omega⟩

theorem countP_gain (q : Tally P → Bool) (p : P) (δ : Tally P → Nat) (us : List (Tally P))
    (h : ∀ t, q t = true → q (bump p (δ t) t) = true) :
    us.countP q ≤ (us.map (fun t => bump p (δ t) t)).countP q := by
  rw [List.countP_map]
  exact List.countP_mono_left (fun t _ ht => h t ht)

theorem spreadIn_gain (m : TwoThirds) (p : P) (δ : Tally P → Nat) (us : List (Tally P))
    (h : spreadIn m p us = true) : spreadIn m p (us.map (fun t => bump p (δ t) t)) = true := by
  have hq := countP_gain (quarter p) p δ us (fun t => quarter_bump p (δ t) t)
  cases m
  · simp only [spreadIn, decide_eq_true_eq, List.length_map] at h ⊢
    omega
  rotate_left
  · rw [scaled_eq_wholeUnits] at h ⊢
    simp only [spreadIn, decide_eq_true_eq, List.length_map] at h ⊢
    omega
  · have hp := countP_gain (partQuarter (2 * us.length % 3) p) p δ us
      (fun t => partQuarter_bump _ (by omega) p (δ t) t)
    simp only [spreadIn, Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq,
      List.length_map] at h ⊢
    obtain ⟨h1, h2⟩ := h
    refine ⟨by omega, ?_⟩
    rcases h2 with h2 | h2
    · exact Or.inl h2
    · exact Or.inr (by omega)

theorem filter_gain (f : Tally P → Bool) (p : P) (δ : Tally P → Nat) (us : List (Tally P))
    (hf : ∀ t d, f (bump p d t) = f t) :
    (us.map (fun t => bump p (δ t) t)).filter f
      = (us.filter f).map (fun t => bump p (δ t) t) := by
  induction us with
  | nil => rfl
  | cons t ts ih =>
      cases h : f t <;> simp [hf, h, ih]

theorem spread_gain (rd : Reading) (r : Return P) (p : P) (δ : Tally P → Nat) (n : Nat)
    (h : spread rd r p = true) : spread rd (gain p δ n r) p = true := by
  obtain ⟨m, f⟩ := rd
  cases f
  · exact spreadIn_gain m p δ _ h
  · simp only [spread, gain, Bool.and_eq_true] at h ⊢
    rw [filter_gain (fun t => !t.isFCT) p δ _ (fun _ _ => rfl),
        filter_gain (fun t => t.isFCT) p δ _ (fun _ _ => rfl)]
    refine ⟨spreadIn_gain m p δ _ h.1, ?_⟩
    rw [List.all_map, List.all_eq_true]
    intro t ht
    exact quarter_bump p (δ t) t (List.all_eq_true.mp h.2 t ht)

/-- A candidate deemed elected stays elected after gaining votes anywhere. -/
theorem gain_keeps_winner (rd : Reading) (r : Return P) (p : P) (δ : Tally P → Nat) (n : Nat)
    (h : deemedElected rd r p = true) : deemedElected rd (gain p δ n r) p = true := by
  simp only [deemedElected, Bool.and_eq_true] at h ⊢
  refine ⟨?_, spread_gain rd r p δ n h.2⟩
  have h1 := h.1
  simp only [highest, gain, Bool.and_eq_true, List.all_eq_true, Bool.or_eq_true,
    decide_eq_true_eq] at h1 ⊢
  refine ⟨h1.1, fun q hq => ?_⟩
  by_cases e : q = p
  · exact Or.inl e
  · rcases h1.2 q hq with h' | h'
    · exact Or.inl h'
    · refine Or.inr ?_
      simp only [ite_eq_right e, ite_eq_left]
      omega

/-! ## 3a. Voiding a State never helps anyone

Buhari v Obasanjo (2005): voiding the election in a State does not change the
base of the two-thirds calculation. Here the voided State stays in the count of
units, and nobody can pass in it. -/

/-- Void the election in the unit called `s`. -/
def voidUnit (s : String) (r : Return P) : Return P :=
  { r with units := r.units.map (fun t => if t.name = s then { t with voided := true } else t) }

theorem countP_void (q : Tally P → Bool) (s : String) (us : List (Tally P))
    (hq : ∀ t : Tally P, q { t with voided := true } = true → q t = true) :
    (us.map (fun t => if t.name = s then { t with voided := true } else t)).countP q
      ≤ us.countP q := by
  rw [List.countP_map]
  apply List.countP_mono_left
  intro t _ ht
  simp only [Function.comp] at ht
  split at ht
  · exact hq t ht
  · exact ht

theorem filter_map_comm (f : Tally P → Bool) (g : Tally P → Tally P) (us : List (Tally P))
    (hf : ∀ t, f (g t) = f t) : (us.map g).filter f = (us.filter f).map g := by
  induction us with
  | nil => rfl
  | cons t ts ih => cases h : f t <;> simp [hf, h, ih]

theorem filter_void (f : Tally P → Bool) (s : String) (us : List (Tally P))
    (hf : ∀ t : Tally P, f { t with voided := true } = f t) :
    (us.map (fun t => if t.name = s then { t with voided := true } else t)).filter f
      = (us.filter f).map (fun t => if t.name = s then { t with voided := true } else t) :=
  filter_map_comm f _ us (fun t => by split; exact hf t; rfl)

theorem spreadIn_void (m : TwoThirds) (p : P) (s : String) (us : List (Tally P))
    (h : spreadIn m p (us.map (fun t => if t.name = s then { t with voided := true } else t)) = true) :
    spreadIn m p us = true := by
  have hq := countP_void (quarter p) s us (fun t ht => by simp [quarter] at ht)
  cases m
  · simp only [spreadIn, decide_eq_true_eq, List.length_map] at h ⊢
    omega
  rotate_left
  · rw [scaled_eq_wholeUnits] at h ⊢
    simp only [spreadIn, decide_eq_true_eq, List.length_map] at h ⊢
    omega
  · have hp := countP_void (partQuarter (2 * us.length % 3) p) s us
      (fun t ht => by simp [partQuarter] at ht)
    simp only [spreadIn, Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq,
      List.length_map] at h ⊢
    obtain ⟨h1, h2⟩ := h
    refine ⟨by omega, ?_⟩
    rcases h2 with h2 | h2
    · exact Or.inl h2
    · exact Or.inr (by omega)

/-- Whoever meets the spread with a State voided also met it before. -/
theorem void_never_helps (rd : Reading) (r : Return P) (p : P) (s : String)
    (h : spread rd (voidUnit s r) p = true) : spread rd r p = true := by
  obtain ⟨m, f⟩ := rd
  cases f
  · exact spreadIn_void m p s _ h
  · simp only [spread, voidUnit, Bool.and_eq_true] at h ⊢
    rw [filter_void (fun t => !t.isFCT) s _ (fun _ => rfl),
        filter_void (fun t => t.isFCT) s _ (fun _ => rfl)] at h
    refine ⟨spreadIn_void m p s _ h.1, ?_⟩
    rw [List.all_map, List.all_eq_true] at h
    rw [List.all_eq_true]
    intro t ht
    have := h.2 t ht
    simp only [Function.comp] at this
    split at this
    · simp [quarter] at this
    · exact this

/-! ## 3b. Enough States is enough, however two-thirds is counted -/

/-- With the FCT as one of the States, a quarter in at least two-thirds of the
units (rounded up) meets the spread under every rounding reading. -/
theorem spread_of_count (m : TwoThirds) (r : Return P) (p : P)
    (h : 2 * r.units.length ≤ 3 * r.units.countP (quarter p)) :
    spread ⟨m, .oneOfTheStates⟩ r p = true := by
  have hw : spreadIn .wholeUnits p r.units = true := by simpa [spreadIn] using h
  cases m
  · exact hw
  · exact wholeUnits_implies_fractional_in p _ hw
  · simp only [spread]; rw [scaled_eq_wholeUnits]; exact hw

/-! ## 4. A second candidate, when there is one, is not the first -/

theorem foldl_better_mem (m : Majority) (r : Return P) (first : P) (l : List P) (acc : Option P)
    (s : P) (h : l.foldl (better m r first) acc = some s) : s ∈ l ∨ acc = some s := by
  induction l generalizing acc with
  | nil => exact Or.inr h
  | cons a t ih =>
      rcases ih (better m r first acc a) h with h' | h'
      · exact Or.inl (List.mem_cons_of_mem _ h')
      · cases acc with
        | none =>
            simp only [better, Option.some.injEq] at h'
            exact Or.inl (h' ▸ List.mem_cons_self ..)
        | some b =>
            simp only [better] at h'
            split at h'
            · exact Or.inl ((Option.some.inj h') ▸ List.mem_cons_self ..)
            · exact Or.inr h'

theorem second_is_not_first (m : Majority) (r : Return P) (first s : P)
    (h : secondCandidate m r first = some s) : s ∈ r.candidates ∧ s ≠ first := by
  rcases foldl_better_mem m r first _ none s h with h' | h'
  · simpa [remaining] using List.mem_filter.mp h'
  · cases h'

end Nigeria134
