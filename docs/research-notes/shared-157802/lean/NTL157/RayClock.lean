import Mathlib.Tactic.LinearCombination
import NTL157.RayBetween

/-! A lexicographic cut of an affine clock is interval convex, even
when a whole piece of the clock is constant. A stage number and the
two coordinates for ties can be included in the same list. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine.Design
open NoThreeLine Finset
open scoped Classical

variable {n l k m : ℕ} {y z t : Grid n}

structure AffineKey where
  X : ℝ
  Y : ℝ
  Z : ℝ

def AffineKey.val (f : AffineKey) (p : Grid n) : ℝ :=
  f.X*p.1.val + f.Y*p.2.val + f.Z

def prior : List AffineKey → Grid n → List ℝ → Prop
  | f::fs, p, b::bs => f.val p < b ∨ (f.val p = b ∧ prior fs p bs)
  | _, _, _ => False

namespace Between
variable (h : Between y z t l k m)
include h

theorem affine (f : AffineKey) :
    ((m:ℝ)-l)*f.val t = ((m:ℝ)-k)*f.val y + ((k:ℝ)-l)*f.val z := by
  unfold AffineKey.val
  linear_combination f.X * h.fst + f.Y * h.snd

variable (hl : l < k) (hm : k < m)
include hl hm

theorem test (f : AffineKey) {b : ℝ} (hy : f.val y ≤ b) (hz : f.val z ≤ b) :
    f.val t < b ∨ (f.val t = b ∧ f.val y = b ∧ f.val z = b) := by
  have hp : 0 < (m:ℝ)-l := sub_pos.mpr (by exact_mod_cast hl.trans hm)
  have h₁ : 0 < (m:ℝ)-k := sub_pos.mpr (by exact_mod_cast hm)
  have h₂ : 0 < (k:ℝ)-l := sub_pos.mpr (by exact_mod_cast hl)
  rcases hy.eq_or_lt with he|he
  · rcases hz.eq_or_lt with hf|hf
    · refine .inr ⟨?_,he,hf⟩
      apply mul_left_cancel₀ hp.ne'
      rw [h.affine,he,hf]
      ring
    · left
      apply lt_of_mul_lt_mul_left _ hp.le
      linarith only [h.affine f,mul_lt_mul_of_pos_left hf h₂,
        mul_le_mul_of_nonneg_left hy h₁.le]
  · left
    apply lt_of_mul_lt_mul_left _ hp.le
    linarith only [h.affine f,mul_lt_mul_of_pos_left he h₁,
      mul_le_mul_of_nonneg_left hz h₂.le]

theorem lex {fs : List AffineKey} {bs : List ℝ}
    (hy : prior fs y bs) (hz : prior fs z bs) : prior fs t bs := by
  induction fs generalizing bs with
  | nil => simp [prior] at hy
  | cons f fs ih =>
    cases bs with
    | nil => simp [prior] at hy
    | cons b bs =>
      simp only [prior] at hy hz ⊢
      have hy' : f.val y ≤ b := hy.elim le_of_lt (fun h => h.1.le)
      have hz' : f.val z ≤ b := hz.elim le_of_lt (fun h => h.1.le)
      rcases h.test hl hm f hy' hz' with ht|⟨ht,he,hf⟩
      · exact .inl ht
      · exact .inr ⟨ht,ih (hy.resolve_left he.not_lt).2 (hz.resolve_left hf.not_lt).2⟩

end Between

structure Face where
  key : AffineKey
  bound : ℝ
  strict : Bool

def Face.holds (f : Face) (p : Grid n) : Prop :=
  f.key.val p < f.bound ∨ (f.strict = false ∧ f.key.val p = f.bound)

theorem Between.face (h : Between y z t l k m) (hl : l < k) (hm : k < m) (f : Face)
    (hy : f.holds y) (hz : f.holds z) : f.holds t := by
  have hy' : f.key.val y ≤ f.bound := hy.elim le_of_lt (fun e => e.2.le)
  have hz' : f.key.val z ≤ f.bound := hz.elim le_of_lt (fun e => e.2.le)
  rcases h.test hl hm f.key hy' hz' with ht|⟨ht,he,_⟩
  · exact .inl ht
  · exact .inr ⟨(hy.resolve_left he.not_lt).1,ht⟩

end NTL157.GridLine.Design

#print axioms NTL157.GridLine.Design.Between.affine
#print axioms NTL157.GridLine.Design.Between.test
#print axioms NTL157.GridLine.Design.Between.lex
#print axioms NTL157.GridLine.Design.Between.face
