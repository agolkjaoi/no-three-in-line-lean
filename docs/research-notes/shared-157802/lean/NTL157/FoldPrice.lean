import NTL157.AngleDual
import Mathlib.Data.Nat.Find
import Mathlib.Data.Nat.Sqrt
import Mathlib.Data.Finset.Max

/-! Integer prices for one nonempty coarse angular bin. The active set
uses the original six-endpoint totals. The reference vector alone is
shifted, so a role rounded to zero may still carry a positive chord. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Fold
open Finset

variable (m : Table.Role → ℕ) (s : ℕ)

/-- If a shift was needed, the previous total exceeded the cutoff.
Even after rounding all 21 entries down the reference remains nonzero. -/
theorem shift_pos (hm : 0 < ∑ i, m i)
    (hs : s = 0 ∨ 100000 < (∑ i, m i) / 2^(s-1)) :
    ∃ i, 0 < m i / 2^s := by
  by_contra! h
  rcases hs with rfl|hs
  · apply (not_le.mpr hm)
    exact sum_nonpos fun i _ => by simpa using h i
  have hle : (∑ i, m i) ≤ 21*2^s := by
    calc
      _ ≤ ∑ _i : Table.Role, 2^s := by
        refine sum_le_sum fun i _ => ?_
        by_contra! hi
        have hn : 1 ≤ m i / 2^s :=
          (Nat.le_div_iff_mul_le (by positivity)).mpr (by rw [one_mul]; exact hi.le)
        exact (not_lt.mpr (h i)) hn
      _ = _ := by rw [sum_const,card_univ,Fintype.card_fin,smul_eq_mul]
  have hl : 100001 * 2^(s-1) ≤ ∑ i, m i :=
    (Nat.le_div_iff_mul_le (by positivity)).mp hs
  have hpow : 2^s ≤ 2^(s-1)*2 := by
    rw [← pow_succ]
    exact Nat.pow_le_pow_right (by decide) (by omega)
  have hp : 0 < 2^(s-1) := by positivity
  omega

private theorem cutoff_exists : ∃ d : ℕ, (∑ i, m i) / 2^d ≤ 100000 := by
  refine ⟨∑ i, m i,?_⟩
  rw [Nat.div_eq_of_lt Nat.lt_two_pow_self]
  decide

/-- The first shift satisfying the reference cutoff in reduce21. -/
def priceShift : ℕ := Nat.find (cutoff_exists m)

theorem priceShift_cut : (∑ i, m i) / 2^(priceShift m) ≤ 100000 :=
  Nat.find_spec (cutoff_exists m)

theorem priceShift_pos (hm : 0 < ∑ i, m i) : ∃ i, 0 < m i / 2^(priceShift m) := by
  apply shift_pos m _ hm
  by_cases he : priceShift m = 0
  · exact Or.inl he
  · refine Or.inr (lt_of_not_ge (Nat.find_min (cutoff_exists m) ?_))
    change priceShift m - 1 < priceShift m
    omega

def activeRoles : Finset Table.Role := univ.filter fun i => 0 < m i

def shifted (i : Table.Role) : ℕ := m i / 2^s

variable (v : Table.Role)

def normInt (v : Table.Role) (m : Table.Role → ℕ) (s : ℕ) : ℕ :=
  Nat.sqrt (Table.F * ∑ i, ∑ j, shifted m s i * Table.price v i j * shifted m s j)

def rateInt (v : Table.Role) (m : Table.Role → ℕ) (s : ℕ) (i : Table.Role) : ℕ :=
  ((2^24) * (∑ j, Table.price v i j * shifted m s j) + normInt v m s - 1) / normInt v m s

private theorem positive_norm (hp : ∃ i, 0 < m i / 2^s) : 0 < normInt v m s := by
  obtain ⟨i,hi⟩ := hp
  refine Nat.sqrt_pos.mpr (Nat.mul_pos (by decide) ?_)
  refine lt_of_lt_of_le ?_ (single_le_sum (fun _ _ => Nat.zero_le _) (mem_univ i))
  refine lt_of_lt_of_le ?_ (single_le_sum (fun _ _ => Nat.zero_le _) (mem_univ i))
  have ht : 0 < Table.price v i i := by
    have hd := (Table.discount_range v i i).2
    unfold Table.price Table.K
    omega
  exact Nat.mul_pos (Nat.mul_pos hi ht) hi

private theorem ceiling (x y : ℕ) (hy : 0 < y) : x ≤ y * ((x+y-1)/y) := by
  have hq := Nat.mod_add_div (x+y-1) y
  have hr := Nat.mod_lt (x+y-1) hy
  omega

/-- Use a sentinel in the minimum, matching the loop initialized at 3R. -/
def basePrice (v : Table.Role) (m : Table.Role → ℕ) (s : ℕ)
    (_hpos : ∃ i, 0 < m i / 2^s) : ℕ :=
  (insert (3*2^24) ((activeRoles m).image (rateInt v m s))).min' (insert_nonempty _ _)

def rates (v : Table.Role) (m : Table.Role → ℕ) (s : ℕ)
    (hpos : ∃ i, 0 < m i / 2^s) : Angle.Prices v where
  E := activeRoles m
  h := shifted m s
  p := rateInt v m s
  R := 2^24
  L := normInt v m s
  hR := by decide
  hL := positive_norm m s v hpos
  hh i _ hi := by
    have hz : m i = 0 := by simpa [activeRoles] using hi
    simp [shifted,hz]
  hl := Nat.sqrt_le' _
  hp _ _ := ceiling _ _ (positive_norm m s v hpos)
  p₀ := basePrice v m s hpos
  hfloor := Nat.cast_nonneg _
  hlow i hi := by
    apply Nat.cast_le.mpr
    exact min'_le _ _ (mem_insert_of_mem (mem_image_of_mem (rateInt v m s) hi))

theorem rates_mem (v : Table.Role) (m : Table.Role → ℕ) (s : ℕ)
    (hpos : ∃ i, 0 < m i / 2^s) (i : Table.Role) :
    i ∈ (rates v m s hpos).E ↔ 0 < m i := by
  change i ∈ activeRoles m ↔ _
  simp [activeRoles]

theorem rates_R (v : Table.Role) (m : Table.Role → ℕ) (s : ℕ)
    (hpos : ∃ i, 0 < m i / 2^s) : (rates v m s hpos).R = 2^24 := rfl

theorem rates_floor (v : Table.Role) (m : Table.Role → ℕ) (s : ℕ)
    (hpos : ∃ i, 0 < m i / 2^s) :
    (rates v m s hpos).p₀ = (basePrice v m s hpos : ℝ) := rfl

end NTL157.Fold

#print axioms NTL157.Fold.shift_pos
#print axioms NTL157.Fold.priceShift_cut
#print axioms NTL157.Fold.priceShift_pos
#print axioms NTL157.Fold.rates
#print axioms NTL157.Fold.rates_mem
#print axioms NTL157.Fold.rates_R
#print axioms NTL157.Fold.rates_floor
