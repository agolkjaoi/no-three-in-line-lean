import NTL157.TuneChords

/-! The overlap of [0,b] and [r-k,r] has integer breakpoints for integer
widths. Interpolation between consecutive knots therefore loses nothing. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Knot

def overlap (b k : ℕ) (r : ℝ) : ℝ :=
  max 0 (min (b:ℝ) r - max 0 (r - k))

theorem vanishes (b k : ℕ) (r : ℝ) (h : r ≤ 0 ∨ (b:ℝ)+k ≤ r) : overlap b k r = 0 := by
  apply max_eq_left
  apply sub_nonpos.mpr
  rcases h with h|h
  · exact (min_le_right _ _).trans (h.trans (le_max_left _ _))
  · exact (min_le_left _ _).trans ((le_sub_iff_add_le.mpr h).trans (le_max_right _ _))

private theorem middle (b k : ℕ) {r : ℝ} (hl : 0 ≤ r) (hu : r ≤ (b:ℝ)+k) :
    overlap b k r = min (b:ℝ) r - max 0 (r-k) := by
  apply max_eq_right
  apply sub_nonneg.mpr
  exact max_le (le_min (Nat.cast_nonneg _) hl)
    (le_min (sub_le_iff_le_add.mpr hu) (sub_le_self _ (Nat.cast_nonneg _)))

private theorem right_end (b : ℕ) (m : ℤ) (s : ℝ) (hl : 0 ≤ s) (hu : s ≤ 1) :
    min (b:ℝ) (m+s) = (1-s)*min (b:ℝ) m + s*min (b:ℝ) (m+1) := by
  rcases le_or_gt (b:ℤ) m with h|h
  · have he : (b:ℝ) ≤ m := by exact_mod_cast h
    rw [min_eq_left (he.trans (le_add_of_nonneg_right hl)), min_eq_left he,
      min_eq_left (he.trans (le_add_of_nonneg_right zero_le_one))]
    ring
  · have he : (m:ℝ)+1 ≤ b := by exact_mod_cast (show m+1 ≤ (b:ℤ) by omega)
    rw [min_eq_right ((add_le_add_right hu _).trans he),
      min_eq_right ((le_add_of_nonneg_right zero_le_one).trans he), min_eq_right he]
    ring

private theorem left_end (k : ℕ) (m : ℤ) (s : ℝ) (hl : 0 ≤ s) (hu : s ≤ 1) :
    max 0 ((m:ℝ)+s-k) = (1-s)*max 0 ((m:ℝ)-k) + s*max 0 ((m:ℝ)+1-k) := by
  rcases le_or_gt (k:ℤ) m with h|h
  · have he : (k:ℝ) ≤ m := by exact_mod_cast h
    rw [max_eq_right (by linarith only [he,hl] : 0 ≤ (m:ℝ)+s-k),
      max_eq_right (sub_nonneg.mpr he), max_eq_right (by linarith only [he] : 0 ≤ (m:ℝ)+1-k)]
    ring
  · have he : (m:ℝ)+1 ≤ k := by exact_mod_cast (show m+1 ≤ (k:ℤ) by omega)
    rw [max_eq_left (by linarith only [he,hu] : (m:ℝ)+s-k ≤ 0),
      max_eq_left (by linarith only [he] : (m:ℝ)-k ≤ 0), max_eq_left (sub_nonpos.mpr he)]
    ring

theorem interpolate (b k : ℕ) (m : ℤ) (s : ℝ) (hl : 0 ≤ s) (hu : s ≤ 1) :
    overlap b k ((m:ℝ)+s) = (1-s)*overlap b k m + s*overlap b k ((m:ℝ)+1) := by
  by_cases hm : m < 0
  · have he : (m:ℝ)+1 ≤ 0 := by exact_mod_cast (show m+1 ≤ 0 by omega)
    rw [vanishes b k _ (Or.inl (by linarith only [he,hu])),
      vanishes b k _ (Or.inl (by linarith only [he])),vanishes b k _ (Or.inl he)]
    ring
  by_cases hm' : (b:ℤ)+k ≤ m
  · have he : (b:ℝ)+k ≤ m := by exact_mod_cast hm'
    rw [vanishes b k _ (Or.inr (he.trans (le_add_of_nonneg_right hl))),
      vanishes b k _ (Or.inr he),
      vanishes b k _ (Or.inr (he.trans (le_add_of_nonneg_right zero_le_one)))]
    ring
  have ha : 0 ≤ (m:ℝ) := by exact_mod_cast not_lt.mp hm
  have hb : (m:ℝ)+1 ≤ (b:ℝ)+k := by exact_mod_cast (show m+1 ≤ (b:ℤ)+k by omega)
  rw [middle b k (add_nonneg ha hl) ((add_le_add_right hu _).trans hb),
    middle b k ha (by linarith only [hb]), middle b k (add_nonneg ha zero_le_one) hb,
    right_end b m s hl hu, left_end k m s hl hu]
  ring

def ticks (b k q f : ℕ) : ℕ := min b (q-f) - (q-f-k)

private theorem cast_cut (u v : ℕ) :
    ((u-v : ℕ):ℝ) = max 0 ((u:ℝ)-v) := by
  rcases le_total u v with h|h
  · rw [Nat.sub_eq_zero_of_le h,Nat.cast_zero,max_eq_left (sub_nonpos.mpr (by exact_mod_cast h))]
  · rw [Nat.cast_sub h,max_eq_right (sub_nonneg.mpr (by exact_mod_cast h))]

theorem ticks_cast (b k q f : ℕ) : overlap b k ((q:ℝ)-f) = (ticks b k q f : ℝ) := by
  rcases le_total q f with h|h
  · rw [vanishes b k _ (Or.inl (sub_nonpos.mpr (by exact_mod_cast h)))]
    simp [ticks,Nat.sub_eq_zero_of_le h]
  · unfold ticks overlap
    rw [cast_cut, Nat.cast_min, cast_cut (q-f), Nat.cast_sub h]

end NTL157.Knot

#print axioms NTL157.Knot.interpolate
#print axioms NTL157.Knot.ticks_cast
#print axioms NTL157.Knot.vanishes
