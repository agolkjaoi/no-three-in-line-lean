import NTL157.OneBin
import NTL157.GroupCount
import NTL157.RoleEvent

/-!
Finite four-point estimate for the corrected table. The pivot tick and
phase are arbitrary. The original slope vector and anisotropic form are
averaged once per event. All three displacements see the same draw.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.Four
open Finset
open scoped Classical

variable {p M n N B k c : ℕ} [Fact p.Prime] [Fact M.Prime]
  {D : Point M} {D' : Point p} {x : ℤ}

theorem event_total {R : ℝ} {d : Point p} (hp : 2 < p) (hB : 0 < B) (hn : B ≤ n)
    (hR : 0 < R) (h1 : R ≤ 1) (mesh : (p:ℝ)*B ≤ M*R)
    (hd : d ≠ 0) (u : Quad p → ℝ) (A : Finset Vec)
    (good : ∀ r ∈ A, Primitive.prim r ∧ Distinct p r ∧ Height r B) :
    (∑ r ∈ A, ((event M r d u R).card:ℝ) / ((sample p M).card:ℝ)) ≤
      price p n R * (B:ℝ)^2 := by
  simp only [div_eq_mul_inv, ← sum_mul]
  rw [← div_eq_mul_inv]
  have h := bin_count hp hB hn hR h1 mesh hd u A good
    (fun r => event M r d u R) (fun _ _ _ ho => mem_filter.mp ho)
  rcases lt_or_eq_of_le (Nat.cast_nonneg (sample p M).card : (0:ℝ) ≤ _) with h₀|h₀
  · rw [div_le_iff₀ h₀, mul_comm]
    exact h
  · rw [← h₀, div_zero]
    exact mul_nonneg (price_nonneg p n hR.le) (sq_nonneg (B:ℝ))

/-- The number k of grid ticks in a normalized radius is at least n. -/
structure Regime (p M n k : ℕ) : Prop where
  odd : 2 < p
  size : n < M
  radius : 0 < k
  narrow : (p:ℝ)*((k:ℝ)/M) ≤ 1
  mesh : n ≤ k

theorem four_sum (h : Regime p M n k) (hN : N ≤ n) {base : ℕ} (hb : 0 < base)
    (hu : IsUnit (p:ZMod M)) (hx : x ∈ Cyclic.ticks (base*p*k))
    (hd : D ≠ 0) (hd' : D' ≠ 0) (θ : ZMod M) (z : Point p)
    (S : Finset Vec) (hS : ∀ r ∈ S, Distinct p r)
    (span : ∀ r ∈ S, ∀ i, (r i).natAbs ≤ N) :
    (∑ r ∈ S, roleFreq base k hu x c D θ z D' r) ≤
      2 * price p n ((p:ℝ)*((k:ℝ)/M)) * (N:ℝ)^3 := by
  let R := (p:ℝ)*((k:ℝ)/M)
  have hp := h.odd
  have hk := h.radius
  have hM := NeZero.pos M
  have hr : 0 < R := by unfold R; positivity
  apply group_count S _ (price_nonneg _ _ hr.le) hS span
    (fun r _ => roleFreq_nonneg _ _ _ _ _ _ _ _ _ r)
  intro g hg hpg B hB A hA
  have hgp : IsUnit (g:ZMod p) :=
    isUnit_iff_ne_zero.mpr (fun e => hpg ((ZMod.natCast_eq_zero_iff _ _).mp e))
  have hgm : IsUnit (g:ZMod M) := by
    apply isUnit_iff_ne_zero.mpr
    intro he
    have hdv := (ZMod.natCast_eq_zero_iff _ _).mp he
    have hgg := mem_Icc.mp hg
    have hs := h.size
    have hm := Nat.le_of_dvd hgg.1 hdv
    omega
  have hBn := (mem_Icc.mp hB).2.trans ((Nat.div_le_self N g).trans hN)
  have hBm : (p:ℝ)*B ≤ M*R := by
    have hbk : (B:ℝ) ≤ k := by exact_mod_cast hBn.trans h.mesh
    have eq : (M:ℝ)*R = (p:ℝ)*k := by unfold R; field_simp
    rw [eq]
    exact mul_le_mul_of_nonneg_left hbk (Nat.cast_nonneg _)
  let v := scaled g D'
  have hv : v ≠ 0 := scaled_ne hgp hd'
  apply le_trans _ (event_total hp (mem_Icc.mp hB).1 hBn hr h.narrow hBm hv
    (fun Q => translation Q z v) A (fun r ha =>
      ⟨(hA r ha).1, (hA r ha).2.1, (hA r ha).2.2.1⟩))
  refine sum_le_sum fun r _ => ?_
  exact roleFreq_le hb hx hd hgm hu c θ z D' r

end NTL157.Four

#print axioms NTL157.Four.event_total
#print axioms NTL157.Four.four_sum
