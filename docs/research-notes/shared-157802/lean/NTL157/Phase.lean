import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Data.Fintype.Prod
import Mathlib.Data.Real.Basic
import Mathlib.Data.ZMod.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-!
# Phase shifts from a strict majority

The difference-set and second-moment steps in Part D5. A row is a fixed
choice of phases. A column is an independent auxiliary shift modulo M.
All bounds below are finite and the variance inequality is unnormalized.
-/

namespace NTL157.Phase

open Finset

/-- Right translation of a strict majority intersects the original set. -/
theorem majority_translate {G : Type*} [AddGroup G] [Fintype G]
    {S : Finset G} (h : Fintype.card G < 2 * S.card) (j : G) :
    ∃ t ∈ S, t + j ∈ S := by
  classical
  by_contra hno
  have hd : Disjoint S (S.image (· + j)) := by
    refine disjoint_left.mpr ?_
    intro w hw hw'
    obtain ⟨t, ht, rfl⟩ := mem_image.mp hw'
    exact hno ⟨t, ht, hw⟩
  have hcard := (S ∪ S.image (· + j)).card_le_univ
  rw [card_union_of_disjoint hd, card_image_of_injective S
    (show Function.Injective (· + j) from fun _ _ e => add_right_cancel e)] at hcard
  omega

variable {J Ω : Type*} [Fintype J]

/-- The set S of shifts with at least one witness. -/
def covered (z : J → ℕ) : Finset J :=
  univ.filter fun j => 0 < z j

/-- A row with coverage at most half pays at least half a squared mean per column.
The centering parameter can be arbitrary. -/
theorem minority_charge (z : J → ℕ) (μ : ℝ)
    (h : 2 * (covered z).card ≤ Fintype.card J) :
    (Fintype.card J : ℝ) * μ^2 ≤ 2 * ∑ j, ((z j : ℝ) - μ)^2 := by
  let T := univ.filter fun j => ¬0 < z j
  have hs : (covered z).card + T.card = Fintype.card J := by
    simpa only [covered, T, card_univ] using
      (card_filter_add_card_filter_not (s := univ) (fun j => 0 < z j))
  have hc : (Fintype.card J : ℝ) ≤ 2 * (T.card : ℝ) := by
    exact_mod_cast (show Fintype.card J ≤ 2 * T.card by omega)
  have hsum : (T.card : ℝ) * μ^2 ≤ ∑ j, ((z j : ℝ) - μ)^2 := by
    calc
      (T.card : ℝ) * μ^2 = ∑ _j ∈ T, μ^2 := by simp
      _ = ∑ j ∈ T, ((z j : ℝ) - μ)^2 := by
        refine sum_congr rfl fun j hj => ?_
        have hz := (mem_filter.mp hj).2
        have he : z j = 0 := by omega
        simp [he]
      _ ≤ _ := sum_le_sum_of_subset_of_nonneg (subset_univ _) (fun j _ _ => sq_nonneg _)
  linarith [mul_le_mul_of_nonneg_right hc (sq_nonneg μ)]

/-- Sum over the bad rows before averaging over the shifts. The factor is two,
independent of the size of the shift space. -/
theorem bad_phase_bound (Z : Ω → J → ℕ) (phases : Finset Ω) (μ : ℝ) :
    ((phases.filter fun p => 2 * (covered (Z p)).card ≤ Fintype.card J).card : ℝ) *
        ((Fintype.card J : ℝ) * μ^2) ≤
      2 * ∑ p ∈ phases, ∑ j, ((Z p j : ℝ) - μ)^2 := by
  let bad := phases.filter fun p => 2 * (covered (Z p)).card ≤ Fintype.card J
  calc
    _ = ∑ _p ∈ bad, (Fintype.card J : ℝ) * μ^2 := by simp [bad]
    _ ≤ ∑ p ∈ bad, 2 * ∑ j, ((Z p j : ℝ) - μ)^2 :=
      sum_le_sum fun p hp => minority_charge _ μ (mem_filter.mp hp).2
    _ ≤ ∑ p ∈ phases, 2 * ∑ j, ((Z p j : ℝ) - μ)^2 :=
      sum_le_sum_of_subset_of_nonneg (filter_subset _ _) fun _ _ _ =>
        mul_nonneg (by norm_num) (sum_nonneg fun _ _ => sq_nonneg _)
    _ = _ := (mul_sum ..).symm

/-- If every row has mean μ exactly as in D5, a minority row pays a full
squared mean per column. Use the square at 2μ on the covered columns. -/
theorem centered_charge (z : J → ℕ) (μ : ℝ)
    (hm : ∑ j, (z j : ℝ) = (Fintype.card J : ℝ) * μ)
    (h : 2 * (covered z).card ≤ Fintype.card J) :
    (Fintype.card J : ℝ) * μ^2 ≤ ∑ j, ((z j : ℝ) - μ)^2 := by
  have hpt (j : J) :
      2 * μ * (z j : ℝ) + μ^2 ≤
        ((z j : ℝ) - μ)^2 + (if 0 < z j then 4 * μ^2 else 0) := by
    split
    · linarith [sq_nonneg ((z j : ℝ) - 2 * μ)]
    · rename_i hn
      have hz : z j = 0 := by omega
      simp [hz]
  have hsum := sum_le_sum (s := univ) (fun j _ => hpt j)
  rw [sum_add_distrib, sum_add_distrib, ← mul_sum, hm, ← sum_filter, sum_const, sum_const,
      nsmul_eq_mul, nsmul_eq_mul, card_univ] at hsum
  have hc : 2 * ((covered z).card : ℝ) ≤ (Fintype.card J : ℝ) := by exact_mod_cast h
  unfold covered at hc
  linarith [mul_le_mul_of_nonneg_right hc (sq_nonneg μ)]

/-! ## Arithmetic of the two witnesses

Use the tick scale of the pivot. Its period is B * M, while the independent
translation j contributes B * j.val. The inputs X and Y are integers representing
the two phases on this same tick scale. -/

variable {M A : ℕ} [NeZero M]

/-- Half-open window test with an explicit integer lift. -/
def hit (B Q X Y R : ℤ) (j : ZMod M) (a b : Fin A) : Prop :=
  ∃ k : ℤ,
    let r := Q * (a.val * X - b.val * Y) + B * j.val - B * M * k
    (-R ≤ r ∧ r < R)

/-- Number of passing candidates in the full A by A square for shift j. -/
noncomputable def count (A : ℕ) (B Q X Y R : ℤ) (j : ZMod M) : ℕ := by
  classical
  exact (univ.filter fun u : Fin A × Fin A => hit B Q X Y R j u.1 u.2).card

private theorem witness {B Q X Y R : ℤ} {j : ZMod M}
    (hj : j ∈ covered (count A B Q X Y R)) :
    ∃ a b : Fin A, hit B Q X Y R j a b := by
  classical
  have hz := (mem_filter.mp hj).2
  unfold count at hz
  obtain ⟨⟨a,b⟩, hab⟩ := card_pos.mp hz
  exact ⟨a,b,(mem_filter.mp hab).2⟩

private theorem add_carry (t j : ZMod M) :
    ∃ c : ℤ, ((t + j).val : ℤ) = t.val + (j.val : ℤ) - M * c := by
  by_cases h : t.val + j.val < M
  · refine ⟨0, ?_⟩
    simp [ZMod.val_add_of_lt h]
  · refine ⟨1, ?_⟩
    have ha := ZMod.val_add_val_of_le (a := t) (b := j) (le_of_not_gt h)
    rw [mul_one]
    omega

private theorem small_change (a b : Fin A) {Q : ℤ} (hQ : 0 ≤ Q) :
    |Q * ((a.val : ℤ) - b.val)| ≤ Q * A := by
  rw [abs_mul, abs_of_nonneg hQ]
  apply mul_le_mul_of_nonneg_left _ hQ
  rw [abs_le]
  omega

/-- Tick form of (D), with the sharper bounds QA and 2R.
The multiple k absorbs the cyclic carry. -/
def allows (A : ℕ) (B Q X Y R : ℤ) (j : ZMod M) : Prop :=
  ∃ u v k : ℤ, Q ∣ u ∧ Q ∣ v ∧ |u| ≤ Q * A ∧ |v| ≤ Q * A ∧
    |u * X - v * Y + B * j.val - B * M * k| ≤ 2 * R

/-- Any majority row supplies simultaneous shifts. No primality condition on M
is needed here. -/
theorem simultaneous {B Q X Y R : ℤ} (hQ : 0 ≤ Q)
    (h : M < 2 * (covered (J := ZMod M) (count A B Q X Y R)).card)
    (j : ZMod M) : allows A B Q X Y R j := by
  obtain ⟨t, ht, hj⟩ := majority_translate ((ZMod.card M).trans_lt h) j
  obtain ⟨a, b, k, h₁, h₂⟩ := witness ht
  obtain ⟨a', b', k', h₃, h₄⟩ := witness hj
  obtain ⟨c, hc⟩ := add_carry t j
  refine ⟨Q * ((a'.val : ℤ) - a.val), Q * ((b'.val : ℤ) - b.val), k' - k + c,
          dvd_mul_right _ _, dvd_mul_right _ _, small_change _ _ hQ, small_change _ _ hQ, ?_⟩
  rw [hc] at h₃ h₄
  rw [abs_le]
  constructor <;> linarith

/-! ## Exact row sums

Let R = B r and 2 r ≤ M. A window translated by any integer number of
ticks contains exactly 2 r of the M positions spaced B ticks apart.
-/

private theorem window_iff {B : ℤ} (hB : 0 < B) (T : ℤ) (r : ℕ)
    (hr : 2 * r ≤ M) (j : ZMod M) :
    (∃ k : ℤ, - (B * r) ≤ T + B * j.val - B * M * k ∧
      T + B * j.val - B * M * k < B * r) ↔
    (((T / B + r : ℤ) : ZMod M) + j).val < 2 * r := by
  have hr' : (2 : ℤ) * r ≤ M := by exact_mod_cast hr
  let q : ℤ := T / B + r + j.val
  have hrem : 0 ≤ T % B := Int.emod_nonneg _ (ne_of_gt hB)
  have hrem' : T % B < B := Int.emod_lt_of_pos _ hB
  have hdecomp (k : ℤ) :
      T + B * j.val - B * M * k + B * r =
      B * (q - M * k) + T % B := by
    unfold q
    linarith [Int.emod_add_mul_ediv T B]
  have hv : ((((T / B + r : ℤ) : ZMod M) + j).val : ℤ) = q % M := by
    rw [← ZMod.val_intCast]
    simp [q]
  constructor
  · rintro ⟨k, hlo, hhi⟩
    have hl : 0 ≤ q - M * k := by
      by_contra! h
      have hn : q - M * k ≤ -1 := by omega
      linarith [hdecomp k, mul_le_mul_of_nonneg_left hn hB.le]
    have hu : q - M * k < 2 * r := by
      by_contra! h
      linarith [hdecomp k, mul_le_mul_of_nonneg_left h hB.le]
    have he : q % M = q - M * k := by
      calc
        q % M = (q - M * k) % M := by simp [Int.sub_emod]
        _ = _ := Int.emod_eq_of_lt hl (hu.trans_le hr')
    omega
  · intro hj
    refine ⟨q / M, ?_, ?_⟩
    · have hp : 0 ≤ q - M * (q / M) := by
        have := Int.emod_add_mul_ediv q (M : ℤ)
        omega
      linarith [hdecomp (q / M), mul_nonneg hB.le hp]
    · have hu : q - M * (q / M) ≤ 2 * r - 1 := by
        have := Int.emod_add_mul_ediv q (M : ℤ)
        omega
      linarith [hdecomp (q / M), mul_le_mul_of_nonneg_left hu hB.le]

open scoped Classical

/-- Exact single-shift count on the M-grid against an arbitrary offset in ticks.
The offset need not be divisible by the tick stride B. -/
theorem window_card {B : ℤ} (hB : 0 < B) (T : ℤ) (r : ℕ) (hr : 2 * r ≤ M) :
    (univ.filter fun j : ZMod M => ∃ k : ℤ,
      -(B * r) ≤ T + B * j.val - B * M * k ∧
      T + B * j.val - B * M * k < B * r).card = 2 * r := by
  simp_rw [window_iff hB T r hr]
  let d := ((T / B + r : ℤ) : ZMod M)
  refine card_eq_of_bijective (fun i _ => (i : ZMod M) - d) ?_ ?_ ?_
  · intro a ha
    refine ⟨(d+a).val, (mem_filter.mp ha).2, ?_⟩
    rw [ZMod.natCast_zmod_val, add_sub_cancel_left]
  · intro i hi
    refine mem_filter.mpr ⟨mem_univ _, ?_⟩
    change (d + (i - d)).val < 2 * r
    rw [add_sub_cancel, ZMod.val_natCast_of_lt (hi.trans_le hr)]
    exact hi
  · intro i j hi hj e
    have hv := congrArg ZMod.val (sub_left_inj.mp e)
    rwa [ZMod.val_natCast_of_lt (hi.trans_le hr), ZMod.val_natCast_of_lt (hj.trans_le hr)] at hv

/-- The sum of the actual counts is phase-independent, even when candidates
coincide. The mean equals 2 r A² / M. -/
theorem count_sum {B : ℤ} (hB : 0 < B) (Q X Y : ℤ) (A r : ℕ) (hr : 2*r ≤ M) :
    ∑ j : ZMod M, count A B Q X Y (B * r) j = A * A * (2*r) := by
  unfold count
  simp_rw [card_filter]
  rw [sum_comm]
  have one (u : Fin A × Fin A) :
      ∑ j : ZMod M, (if hit B Q X Y (B * r) j u.1 u.2 then 1 else 0 : ℕ) = 2*r := by
    rw [← card_filter]
    exact window_card hB (Q * (u.1.val * X - u.2.val * Y)) r hr
  simp_rw [one]
  simp [Fintype.card_prod]

/-- The second-moment estimate for actual simultaneous-shift failures, with
constant 1. The scaling by B converts the row half-width r/M to integer ticks. -/
theorem shift_failure_bound {B Q : ℤ} (hB : 0 < B) (hQ : 0 ≤ Q)
    (A r : ℕ) (hr : 2*r ≤ M) (phases : Finset Ω) (X Y : Ω → ℤ) :
    let μ := (A : ℝ) * A * (2 * r) / M
    let fail := phases.filter fun p =>
      ¬∀ j : ZMod M, allows A B Q (X p) (Y p) (B*r) j
    (fail.card : ℝ) * ((M : ℝ) * μ^2) ≤
      ∑ p ∈ phases, ∑ j : ZMod M, ((count A B Q (X p) (Y p) (B*r) j : ℝ) - μ)^2 := by
  intro μ fail
  let Z (p : Ω) (j : ZMod M) := count A B Q (X p) (Y p) (B*r) j
  have hm (p : Ω) : ∑ j, (Z p j : ℝ) = (Fintype.card (ZMod M) : ℝ) * μ := by
    have hM : (M : ℝ) ≠ 0 := by exact_mod_cast NeZero.ne M
    unfold Z μ
    rw [← Nat.cast_sum, count_sum hB Q _ _ A r hr, ZMod.card, mul_div_cancel₀ _ hM]
    push_cast
    rfl
  have hrow (p : Ω) (hp : p ∈ fail) :
      (M : ℝ) * μ^2 ≤ ∑ j, ((Z p j : ℝ) - μ)^2 := by
    have hsmall : 2 * (covered (Z p)).card ≤ Fintype.card (ZMod M) := by
      rw [ZMod.card]
      by_contra! h
      exact (mem_filter.mp hp).2 (simultaneous hQ h)
    simpa only [ZMod.card] using centered_charge (Z p) μ (hm p) hsmall
  calc
    _ = ∑ _p ∈ fail, (M : ℝ) * μ^2 := by simp
    _ ≤ ∑ p ∈ fail, ∑ j, ((Z p j : ℝ) - μ)^2 := sum_le_sum hrow
    _ ≤ ∑ p ∈ phases, ∑ j, ((Z p j : ℝ) - μ)^2 :=
      sum_le_sum_of_subset_of_nonneg (filter_subset _ _) fun _ _ _ =>
        sum_nonneg fun _ _ => sq_nonneg _

#print axioms majority_translate
#print axioms bad_phase_bound
#print axioms simultaneous
#print axioms count_sum
#print axioms shift_failure_bound

end NTL157.Phase
