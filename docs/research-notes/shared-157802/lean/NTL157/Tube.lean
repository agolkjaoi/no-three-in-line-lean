import NTL157.Normal
import NTL157.Primitive
import Mathlib.Algebra.Order.Archimedean.Real.Basic
import Mathlib.Data.Int.Interval
import Mathlib.Tactic.FieldSimp

/-!
D3. Direct comparison of two lifts with the same normal removes the
need to count possible integer parts of the phase. The translated
M-grid may depend arbitrarily on the form.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.Four
open Finset
open scoped Classical

variable {p B M : ℕ} {r s w l : Vec} {σ τ : ZMod p} {u v R : ℝ}

/-- A set of points on the cyclic grid within C ticks of any one
of its members. No short-arc or non-wrap assumption is needed. -/
theorem grid_count [NeZero M] (S : Finset (ZMod M)) {C : ℝ} (hC : 0 ≤ C)
    (near : ∀ x ∈ S, ∀ y ∈ S, ∃ k : ℤ,
      |(x.val:ℝ) - y.val - M*(k:ℝ)| ≤ C) :
    (S.card:ℝ) ≤ 2*C + 1 := by
  rcases S.eq_empty_or_nonempty with h|⟨y,hy⟩
  · rw [h, card_empty, Nat.cast_zero]
    positivity
  let a : ℕ := ⌊C⌋₊
  let T := Icc (-(a:ℤ)) (a:ℤ)
  have sub : S ⊆ T.image (fun j : ℤ => (j:ZMod M) + y) := by
    intro x hx
    obtain ⟨k,hk⟩ := near x hx y hy
    let m : ℤ := (x.val:ℤ) - y.val - (M:ℤ)*k
    have hm : (m.natAbs:ℝ) ≤ C := by
      rw [Nat.cast_natAbs, Int.cast_abs]
      simpa [m] using hk
    have hn : m.natAbs ≤ a := Nat.le_floor hm
    refine mem_image.mpr ⟨m, mem_Icc.mpr (by omega), ?_⟩
    simp [m]
  have hc : T.card = 2*a+1 := by
    rw [show T = Icc (-(a:ℤ)) (a:ℤ) from rfl, Int.card_Icc]
    omega
  have hb : S.card ≤ 2*a+1 := (card_le_card sub).trans (card_image_le.trans hc.le)
  have h' : (S.card:ℝ) ≤ 2*(a:ℝ)+1 := by exact_mod_cast hb
  have ha : (a:ℝ) ≤ C := Nat.floor_le hC
  linarith

variable [Fact p.Prime]

/-- The same normal forces the same field value. The difference of the
integer lifts then belongs to p ℤ r, by primitivity and one unit coordinate. -/
theorem lift_diff (hr : Distinct p r) (hpr : Primitive.prim r)
    (hs : Tube p r s σ u (2*R)) (hw : Tube p r w τ v (2*R))
    (he : cross r s = cross r w) :
    ∃ k : ℤ, ∀ i, s i - w i = (p:ℤ)*k*r i := by
  have eq := sigma_unique hr hs hw he
  obtain ⟨m,hm⟩ := Primitive.parallel (s := fun i => s i - w i) hpr (cross_eq he)
  have h0 : (m:ZMod p) * r 0 = 0 := by
    rw [← Int.cast_mul, ← hm 0, Int.cast_sub, hs.residue, hw.residue, eq, sub_self]
  obtain ⟨k,hk⟩ := (ZMod.intCast_zmod_eq_zero_iff_dvd m p).mp
    ((mul_eq_zero.mp h0).resolve_right (hr.nz 0))
  exact ⟨k, fun i => by rw [← hk]; exact hm i⟩

theorem phase_gap (hr : Distinct p r) (hpr : Primitive.prim r) (hb : Height r B)
    (hs : Tube p r s σ u (2*R)) (hw : Tube p r w τ v (2*R))
    (he : cross r s = cross r w) :
    ∃ k : ℤ, |u - v - k| * ((p:ℝ)*B) ≤ 4*R := by
  obtain ⟨k,hk⟩ := lift_diff hr hpr hs hw he
  obtain ⟨i,hi⟩ := hb.top
  have hh : |(r i:ℝ)| = B := by
    rw [← Int.cast_abs, ← Nat.cast_natAbs, hi]
  have hd : (s i:ℝ) - w i = p * (k:ℝ) * r i := by exact_mod_cast hk i
  have heq : (u-v-(k:ℝ)) * ((p:ℝ)*r i) =
      (p*u*(r i:ℝ)-s i) - (p*v*(r i:ℝ)-w i) := by linarith only [hd]
  refine ⟨k, ?_⟩
  have h := (abs_sub _ _).trans (add_le_add (hs.close i) (hw.close i))
  rw [← heq, abs_mul, abs_mul, hh, abs_of_nonneg (Nat.cast_nonneg p : (0:ℝ) ≤ p)] at h
  linarith only [h]

variable [NeZero M]

def matchSet (M : ℕ) [NeZero M] (r l : Vec) (σ : ZMod p) (u R : ℝ) : Finset (ZMod M) :=
  univ.filter fun x => ∃ s, Tube p r s σ ((x.val:ℝ)/M+u) (2*R) ∧ cross r s = l

theorem match_count (hr : Distinct p r) (hpr : Primitive.prim r) (hb : Height r B)
    (hB : 0 < B) (hR : 0 < R) (mesh : (p:ℝ)*B ≤ M*R)
    (l : Vec) (σ : ZMod p) (u : ℝ) :
    ((matchSet M r l σ u R).card:ℝ) ≤ 9*M*R/((p:ℝ)*B) := by
  have hp := Fact.out (p := p.Prime) |>.pos
  have hM := NeZero.pos M
  have hden : (0:ℝ) < p*(B:ℝ) := by positivity
  apply le_trans (grid_count _ (C := 4*M*R/((p:ℝ)*B)) (by positivity) ?_)
  · field_simp
    linarith only [mesh]
  intro x hx y hy
  obtain ⟨s, hs, es⟩ := (mem_filter.mp hx).2
  obtain ⟨w, hw, ew⟩ := (mem_filter.mp hy).2
  obtain ⟨k, hk⟩ := phase_gap hr hpr hb hs hw (es.trans ew.symm)
  refine ⟨k, (le_div_iff₀ hden).mpr ?_⟩
  have eq : (x.val:ℝ) - y.val - M*(k:ℝ) =
      M * ((x.val:ℝ)/M+u-((y.val:ℝ)/M+u)-k) := by field_simp; ring
  rw [eq, abs_mul, abs_of_nonneg (Nat.cast_nonneg M : (0:ℝ) ≤ M), mul_assoc]
  exact (mul_le_mul_of_nonneg_left hk (Nat.cast_nonneg M)).trans_eq (by ring)

end NTL157.Four
#print axioms NTL157.Four.grid_count
#print axioms NTL157.Four.lift_diff
#print axioms NTL157.Four.phase_gap
#print axioms NTL157.Four.match_count
