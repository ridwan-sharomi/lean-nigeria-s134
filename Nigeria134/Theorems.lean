import Nigeria134.Rule

/-! # Theorems that hold for every possible return -/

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
    simp only [quarter, partQuarter, decide_eq_true_eq] at ht ⊢
    have h3 : 2 * us.length % 3 ≤ 3 := by omega
    have := Nat.mul_le_mul_right t.total h3
    omega
  refine ⟨by omega, ?_⟩
  by_cases h0 : 2 * us.length % 3 = 0
  · exact Or.inl h0
  · exact Or.inr (by omega)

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
  simp only [quarter, bump, decide_eq_true_eq, ite_eq_left] at h ⊢
  omega

theorem partQuarter_bump (rem : Nat) (hr : rem ≤ 2) (p : P) (d : Nat) (t : Tally P)
    (h : partQuarter rem p t = true) : partQuarter rem p (bump p d t) = true := by
  simp only [partQuarter, bump, decide_eq_true_eq, ite_eq_left] at h ⊢
  have := Nat.mul_le_mul_right d hr
  rw [Nat.mul_add]
  omega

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
