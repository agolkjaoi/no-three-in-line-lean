import NTL157.Tilt
import Mathlib.Data.Real.Basic
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Positivity

/-!
The integer kernel of Part C. Its numerator is the same finite set used by
the two-test injection in Tilt. Half-open endpoints are counted exactly.
-/
set_option autoImplicit false
open Finset NTL157.Cyclic NTL157.Tilt
open scoped Classical

namespace NTL157.Kernel

variable {N r s p : ℕ}

/-- Number of ticks in a specified residue class. -/
def fiber (N r : ℕ) (a : ℤ) : ℕ :=
  ((ticks r).filter fun x => (N : ℤ) ∣ x - a).card

/-- Counting multiples on the corresponding left-open, right-closed interval
gives an endpoint formula involving only Euclidean division. -/
theorem fiber_card (hn : 0 < N) (r : ℕ) (a : ℤ) :
    (fiber N r a : ℤ) = ((r : ℤ) - 1 - a) / N - (-(r : ℤ) - 1 - a) / N := by
  let l := -(r : ℤ) - 1 - a
  let h := (r : ℤ) - 1 - a
  let F : ℤ → ℤ := fun x => a + N*x
  have hn' : 0 < (N : ℤ) := by omega
  have he : ((ticks r).filter fun x => (N : ℤ) ∣ x-a) =
      (Ioc (l / N) (h / N)).image F := by
    ext x
    simp only [mem_filter, ticks, mem_Ico, mem_image, mem_Ioc,
      Int.ediv_lt_iff_lt_mul hn', Int.le_ediv_iff_mul_le hn']
    constructor
    · rintro ⟨⟨hx,hy⟩,y,hxy⟩
      refine ⟨y, ?_, ?_⟩
      · rw [mul_comm y]
        unfold l h
        omega
      · unfold F
        omega
    · rintro ⟨y,⟨hy,hz⟩,rfl⟩
      rw [mul_comm y] at hy hz
      unfold l at hy
      unfold h at hz
      unfold F
      exact ⟨by omega, y, by ring⟩
  have hi : Function.Injective F := by
    intro x y heq
    exact mul_left_cancel₀ hn'.ne' (add_left_cancel heq)
  have hle : l / N ≤ h / N := Int.ediv_le_ediv hn' (by unfold l h; omega)
  unfold fiber
  rw [he, card_image_of_injective _ hi, Int.card_Ioc, Int.toNat_of_nonneg (sub_nonneg.mpr hle)]

theorem fiber_error (hn : 0 < N) (r : ℕ) (a : ℤ) :
    (N : ℤ) * fiber N r a - 2 * (r : ℤ) =
      (-(r : ℤ) - 1 - a) % N - ((r : ℤ) - 1 - a) % N := by
  rw [fiber_card hn, mul_sub]
  have h1 := Int.emod_add_mul_ediv (-(r : ℤ) - 1 - a) (N : ℤ)
  have h2 := Int.emod_add_mul_ediv ((r : ℤ) - 1 - a) (N : ℤ)
  omega

theorem fiber_bounds (hn : 0 < N) (r : ℕ) (a : ℤ) :
    |(N : ℝ) * fiber N r a - 2 * (r : ℝ)| ≤ N := by
  have hi : 0 < (N : ℤ) := by omega
  have h1 := Int.emod_nonneg (-(r : ℤ) - 1 - a) hi.ne'
  have h2 := Int.emod_nonneg ((r : ℤ) - 1 - a) hi.ne'
  have h3 := Int.emod_lt_of_pos (-(r : ℤ) - 1 - a) hi
  have h4 := Int.emod_lt_of_pos ((r : ℤ) - 1 - a) hi
  have err := fiber_error hn r a
  have h₁ : 2*r ≤ N * fiber N r a + N := by omega
  have h₂ : N * fiber N r a ≤ 2*r + N := by omega
  have lo : 2*(r : ℝ) ≤ N * (fiber N r a : ℝ) + N := by exact_mod_cast h₁
  have up : (N : ℝ) * fiber N r a ≤ 2*r + N := by exact_mod_cast h₂
  exact abs_le.mpr ⟨by linarith only [lo], by linarith only [up]⟩

theorem fiber_exact (hn : 0 < N) (hr : N ∣ 2*r) (a : ℤ) :
    (N : ℝ) * fiber N r a = 2 * (r : ℝ) := by
  have hd : (N : ℤ) ∣ 2 * (r : ℤ) := by exact_mod_cast hr
  have he : (-(r : ℤ) - 1 - a) ≡ ((r : ℤ) - 1 - a) [ZMOD N] :=
    Int.modEq_iff_dvd.mpr (by convert hd using 1; ring)
  have h := fiber_error hn r a
  rw [show (-(r : ℤ) - 1 - a) % N = ((r : ℤ) - 1 - a) % N from he, sub_self] at h
  exact_mod_cast sub_eq_zero.mp h

theorem card_by_second (N r s : ℕ) (w : ℤ) :
    (pairs N r s w).card = ∑ y ∈ ticks s, fiber N r (y+w) := by
  unfold pairs fiber
  simp only [card_filter, sum_product]
  rw [sum_comm]
  simp only [sub_add_eq_sub_sub]

theorem swap (N r s : ℕ) (w : ℤ) :
    (pairs N r s w).card = (pairs N s r (-w)).card := by
  apply card_equiv (Equiv.prodComm ℤ ℤ)
  rintro ⟨x,y⟩
  change (x,y) ∈ pairs N r s w ↔ (y,x) ∈ pairs N s r (-w)
  simp only [pairs, mem_filter, mem_product]
  rw [and_comm (a := x ∈ ticks r), show y - x - -w = -(x - y - w) by ring, dvd_neg]


/-- Bound the error in the raw count by counting for each fixed second
coordinate. The roles of the two coordinates may subsequently be exchanged. -/
theorem raw_error (hn : 0 < N) (r s : ℕ) (w : ℤ) :
    |(N : ℝ) * (pairs N r s w).card - 4*r*s| ≤ 2*s*N := by
  have he : (4 : ℝ)*r*s = ∑ _ ∈ ticks s, (2 : ℝ)*r := by
    rw [sum_const, card_ticks, nsmul_eq_mul, Nat.cast_mul, Nat.cast_ofNat]
    ring
  rw [card_by_second, Nat.cast_sum, mul_sum, he, ← sum_sub_distrib]
  calc
    _ ≤ ∑ y ∈ ticks s, |(N : ℝ) * fiber N r (y + w) - 2*r| := abs_sum_le_sum_abs _ _
    _ ≤ ∑ _ ∈ ticks s, (N : ℝ) := sum_le_sum fun _ _ => fiber_bounds hn r _
    _ = _ := by rw [sum_const, card_ticks, nsmul_eq_mul, Nat.cast_mul, Nat.cast_ofNat]

theorem raw_exact (hn : 0 < N) (hr : N ∣ 2*r) (s : ℕ) (w : ℤ) :
    (N : ℝ) * (pairs N r s w).card = 4*r*s := by
  rw [card_by_second, Nat.cast_sum, mul_sum]
  simp_rw [fiber_exact hn hr]
  rw [sum_const, card_ticks, nsmul_eq_mul, Nat.cast_mul, Nat.cast_ofNat]
  ring

noncomputable def D (N r s : ℕ) (w : ℤ) : ℝ :=
  (N : ℝ) * (pairs N r s w).card / (4*r*s)

theorem D_swap (N r s : ℕ) (w : ℤ) : D N r s w = D N s r (-w) := by
  unfold D
  rw [swap N r s, mul_right_comm (4 : ℝ)]

private theorem bound_first (hn : 0 < N) (hr : 0 < r) (hs : 0 < s) (w : ℤ) :
    |D N r s w - 1| ≤ N / (2*(r : ℝ)) := by
  have hden : 0 < (4 : ℝ)*r*s := by positivity
  unfold D
  rw [div_sub_one hden.ne', abs_div, abs_of_pos hden, div_le_div_iff₀ hden (by positivity)]
  exact (mul_le_mul_of_nonneg_right (raw_error hn r s w)
    (by positivity : (0 : ℝ) ≤ 2*r)).trans_eq (by ring)

/-- W1, discrepancy controlled by the longer window. -/
theorem discrepancy (hn : 0 < N) (hr : 0 < r) (hs : 0 < s) (w : ℤ) :
    |D N r s w - 1| ≤ N / (2*(max r s : ℕ) : ℝ) := by
  rcases le_total s r with h|h
  · rw [max_eq_left h]
    exact bound_first hn hr hs w
  · rw [max_eq_right h, D_swap]
    exact bound_first hn hs hr _

theorem D_exact (hn : 0 < N) (hr : 0 < r) (hs : 0 < s) (w : ℤ)
    (hd : N ∣ 2*r ∨ N ∣ 2*s) : D N r s w = 1 := by
  rcases hd with h|h
  · unfold D
    rw [raw_exact hn h, div_self (by positivity)]
  · rw [D_swap]
    unfold D
    rw [raw_exact hn h, div_self (by positivity)]

/-- W1, support, in the form of an explicit integer translate. -/
theorem support (hn : 0 < N) {w : ℤ} (hd : 0 < D N r s w) :
    ∃ k : ℤ, |(w : ℝ)/N - k| ≤ ((r : ℝ)+s)/N := by
  have hc : 0 < (pairs N r s w).card := by
    by_contra! h
    have h0 := Nat.eq_zero_of_le_zero h
    simp [D,h0] at hd
  obtain ⟨⟨x,y⟩, hxy⟩ := card_pos.mp hc
  obtain ⟨hm, k, he⟩ := mem_filter.mp hxy
  simp only [mem_product, ticks, mem_Ico] at hm
  change x - y - w = (N : ℤ) * k at he
  have b : |w - (-k) * (N : ℤ)| ≤ (r : ℤ)+s := by
    rw [neg_mul, mul_comm k]
    exact abs_le.mpr ⟨by omega, by omega⟩
  refine ⟨-k, ?_⟩
  have hn' : (0 : ℝ) < N := by positivity
  rw [div_sub' hn'.ne', mul_comm (N : ℝ), abs_div, abs_of_pos hn']
  apply div_le_div_of_nonneg_right _ hn'.le
  exact_mod_cast b

/-- Every residue at modulus N occurs in exactly one of the p lifts to
modulus p*N. This is an integer identity before applying normalization. -/
private theorem split_dvd (hn : 0 < N) (hp : 0 < p) (z : ℤ) :
    (∑ j ∈ range p, if (((p*N : ℕ) : ℤ) ∣ z - (j : ℤ)*N) then 1 else 0) =
      if ((N : ℤ) ∣ z) then 1 else (0 : ℕ) := by
  have hn0 : (N : ℤ) ≠ 0 := by omega
  have hp0 : 0 < (p : ℤ) := by omega
  by_cases hd : (N : ℤ) ∣ z
  · rw [if_pos hd]
    obtain ⟨k,rfl⟩ := hd
    let j₀ := (k % p).toNat
    have hl := Int.emod_nonneg k hp0.ne'
    have hu := Int.emod_lt_of_pos k hp0
    have hj₀ : j₀ ∈ range p := by rw [mem_range]; unfold j₀; omega
    have lift (j : ℕ) (hj : j ∈ range p) :
        (((p*N : ℕ) : ℤ) ∣ (N : ℤ)*k - (j : ℤ)*N) ↔ j = j₀ := by
      rw [mem_range] at hj
      rw [Nat.cast_mul, mul_comm (p : ℤ), mul_comm (j : ℤ), ← mul_sub,
        mul_dvd_mul_iff_left hn0, ← Int.modEq_iff_dvd]
      change ((j : ℤ) % p = k % p) ↔ j = j₀
      rw [Int.emod_eq_of_lt (by omega) (by omega)]
      unfold j₀
      omega
    rw [sum_eq_single_of_mem j₀ hj₀, if_pos ((lift j₀ hj₀).mpr rfl)]
    exact fun j hj hne => if_neg (fun he => hne ((lift j hj).mp he))
  · rw [if_neg hd]
    refine sum_eq_zero fun j _ => if_neg ?_
    rintro ⟨k, hk⟩
    apply hd
    refine ⟨p*k+j, ?_⟩
    rw [Nat.cast_mul] at hk
    linarith only [hk]

theorem split_card (hn : 0 < N) (hp : 0 < p) (r s : ℕ) (w : ℤ) :
    (∑ j ∈ range p, (pairs (p*N) r s (w + (j : ℤ)*N)).card) =
      (pairs N r s w).card := by
  simp only [pairs, card_filter, sub_add_eq_sub_sub]
  rw [sum_comm]
  exact sum_congr rfl fun _ _ => split_dvd hn hp _

/-- Part C, equation (C). -/
theorem average (hn : 0 < N) (hp : 0 < p) (r s : ℕ) (w : ℤ) :
    (∑ j ∈ range p, D (p*N) r s (w + (j : ℤ)*N)) / p = D N r s w := by
  have hs : (∑ j ∈ range p, ((pairs (p*N) r s (w + (j : ℤ)*N)).card : ℝ)) =
      ((pairs N r s w).card : ℝ) := by exact_mod_cast split_card hn hp r s w
  unfold D
  simp only [div_eq_mul_inv]
  rw [← sum_mul, ← mul_sum, hs, Nat.cast_mul]
  have hp' : (p : ℝ) ≠ 0 := by positivity
  rw [show (p : ℝ)*N * (pairs N r s w).card * (4*r*s : ℝ)⁻¹ * (p : ℝ)⁻¹ =
        (p * (p : ℝ)⁻¹) * ((N : ℝ) * (pairs N r s w).card * (4*r*s : ℝ)⁻¹)
        by ring, mul_inv_cancel₀ hp', one_mul]

/-- The argument of the kernel is a residue class. -/
theorem periodic {w w' : ℤ} (h : (N : ℤ) ∣ w-w') (r s : ℕ) :
    D N r s w = D N r s w' := by
  have he : pairs N r s w = pairs N r s w' := by
    ext x
    simp only [pairs, mem_filter]
    refine and_congr_right fun _ => ?_
    constructor
    · intro hd
      rw [show x.1 - x.2 - w' = (x.1 - x.2 - w) + (w - w') by ring]
      exact dvd_add hd h
    · intro hd
      rw [show x.1 - x.2 - w = (x.1 - x.2 - w') - (w - w') by ring]
      exact dvd_sub hd h
  rw [D,D,he]

/-- Residue-indexed form of (C). -/
theorem average_zmod [NeZero p] (hn : 0 < N) (r s : ℕ) (w : ℤ) :
    (∑ j : ZMod p, D (p*N) r s (w + (j.val : ℤ)*N)) / p = D N r s w := by
  rw [← average hn (NeZero.pos p) r s w]
  congr 1
  symm
  refine sum_bij' (fun j _ => (j : ZMod p)) (fun j _ => j.val)
    (fun _ _ => mem_univ _) (fun j _ => mem_range.mpr j.val_lt) ?_ ?_ ?_
  · exact fun _ hj => ZMod.val_natCast_of_lt (mem_range.mp hj)
  · exact fun j _ => ZMod.natCast_zmod_val j
  · intro j hj
    rw [ZMod.val_natCast_of_lt (mem_range.mp hj)]

/-- Any representatives giving a permutation of the residue classes work.
This includes the affine shifts produced by a unit in D4 and D5. -/
theorem average_equiv [NeZero p] (hn : 0 < N) (r s : ℕ) (w : ℤ)
    (e : ZMod p ≃ ZMod p) (g : ZMod p → ℤ) (hg : ∀ j, (g j : ZMod p) = e j) :
    (∑ j : ZMod p, D (p*N) r s (w + g j * N)) / p = D N r s w := by
  rw [← average_zmod (p := p) hn r s w]
  congr 1
  apply Fintype.sum_equiv e
  intro j
  apply periodic
  have hd : (p : ℤ) ∣ g j - ((e j).val : ℤ) := by
    rw [← ZMod.intCast_eq_intCast_iff_dvd_sub, hg, Int.cast_natCast, ZMod.natCast_zmod_val]
  obtain ⟨k,hk⟩ := hd
  refine ⟨k, ?_⟩
  rw [Nat.cast_mul]
  linarith only [congrArg (· * (N : ℤ)) hk]

/-- Inject all existing pairs into enlarged windows. The shifts a,b need only
match the change of the prescribed difference modulo the period. -/
theorem enlarge_card {r' s' : ℕ} {w w' a b : ℤ}
    (hr : r + a.natAbs ≤ r') (hs : s + b.natAbs ≤ s')
    (hd : (N : ℤ) ∣ w + a - b - w') :
    (pairs N r s w).card ≤ (pairs N r' s' w').card := by
  apply card_le_card_of_injOn (fun t : ℤ × ℤ => (t.1 + a, t.2 + b))
  · rintro ⟨x,y⟩ h
    change (x,y) ∈ pairs N r s w at h
    change (x+a,y+b) ∈ pairs N r' s' w'
    simp only [pairs, mem_filter, mem_product, ticks, mem_Ico] at h ⊢
    refine ⟨by omega, ?_⟩
    rw [show x+a-(y+b)-w' = (x-y-w) + (w+a-b-w') by ring]
    exact dvd_add h.2 hd
  · rintro ⟨x,y⟩ _ ⟨x',y'⟩ _ h
    exact Prod.ext (add_right_cancel (Prod.mk.inj h).1) (add_right_cancel (Prod.mk.inj h).2)

/-- Enlargement costs just the ratio of the two areas after normalization.
In D5 one of the coordinate shifts can be set to zero. -/
theorem enlarge {r' s' : ℕ} {w w' a b : ℤ}
    (hr : r + a.natAbs ≤ r') (hs : s + b.natAbs ≤ s')
    (hd : (N : ℤ) ∣ w + a - b - w') (hr₀ : 0 < r) (hs₀ : 0 < s) :
    D N r s w ≤ ((r' : ℝ)*s'/(r*s : ℝ)) * D N r' s' w' := by
  have hr' : 0 < r' := by omega
  have hs' : 0 < s' := by omega
  have hc : ((pairs N r s w).card : ℝ) ≤ (pairs N r' s' w').card := by
    exact_mod_cast enlarge_card hr hs hd
  unfold D
  calc
    _ ≤ (N : ℝ) * (pairs N r' s' w').card / (4*r*s : ℝ) :=
      div_le_div_of_nonneg_right (mul_le_mul_of_nonneg_left hc (by positivity)) (by positivity)
    _ = _ := by field_simp

#print axioms NTL157.Kernel.enlarge
#print axioms NTL157.Kernel.periodic
#print axioms NTL157.Kernel.average_equiv
#print axioms NTL157.Kernel.split_card
#print axioms NTL157.Kernel.average
#print axioms NTL157.Kernel.discrepancy
#print axioms NTL157.Kernel.D_exact
#print axioms NTL157.Kernel.support
#print axioms NTL157.Kernel.fiber_bounds
#print axioms NTL157.Kernel.fiber_exact
#print axioms NTL157.Kernel.card_by_second
#print axioms NTL157.Kernel.swap

end NTL157.Kernel
