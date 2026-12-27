import NTL157.Charge
import NTL157.LeafStep

/-! Penalize a complete list using just the current line and pair
counters. No history of discounts needs to be carried in the state. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Sweep.Params
open Finset Score
open scoped Classical
variable {J : Type} [DecidableEq J] (a : Params J)

def φ (s : State J) (F : Finset J) (skip : J → Finset J → Prop) (w : J → ℝ) :=
  weighted F (Real.exp (-a.cost s F skip)) w

def mult (s : State J) (skip : J → Finset J → Prop) (i : J) (X : Bool) (x : J) :=
  if x ∈ s.live.erase i ∧ 0 < a.c s (a.net.link i x) ∧ ¬skip x (a.net.link i x)
  then a.update s i X (a.net.link i x) else 1

variable {a} {s : State J} {F : Finset J} {skip : J → Finset J → Prop}
    {w : J → ℝ} {i x : J} {g : Bool → J → ℝ}

theorem mult_eq (hx : x ∈ F) (X : Bool) :
    a.mult s skip i X x =
      ratio (s.credit i) (a.active s F skip i) (fun j => a.c s (a.net.link i j)) X x := by
  simp only [mult,ratio,active,mem_filter,hx,true_and,update]

omit [DecidableEq J] in
theorem φ_nn (hw : ∀ x ∈ F, 0 ≤ w x) : 0 ≤ a.φ s F skip w :=
  weighted_nn (Real.exp_pos _).le hw

omit [DecidableEq J] in
theorem φ_cover {B : ℝ} (hc : a.cost s F skip ≤ B) (hw : ∀ x ∈ F, 0 ≤ w x) :
    (∏ x ∈ F, w x) ≤ Real.exp B * a.φ s F skip w := by
  unfold φ weighted
  rw [← mul_assoc, ← Real.exp_add]
  exact le_mul_of_one_le_left (prod_nonneg hw) (Real.one_le_exp_iff.mpr (by linarith))

/-- Covers both ordinary trials and a marked factor replaced by X. -/
theorem φ_step (h : a.Fit) (v : a.Valid s) (hi : i ∈ s.live)
    (hw : ∀ x ∈ F, 0 ≤ w x) (hg : ∀ X, ∀ x ∈ F, 0 ≤ g X x)
    (hu : ∀ X, ∀ x ∈ F, x ≠ i → g X x ≤ w x * a.mult s skip i X x)
    (he : i ∈ F → (∀ X, g X i ≤ w i) ∨
      (w i = s.credit i ∧ g false i = 0 ∧ g true i ≤ 1)) :
    average (s.credit i) (a.φ (a.advance s i false) F skip (g false))
      (a.φ (a.advance s i true) F skip (g true)) ≤ a.φ s F skip w := by
  have hp := (v.prob h hi)
  have hh := (v.quiet _ hi).2.1.le.trans h.half
  let A := a.active s F skip i
  let c' := fun j => a.c s (a.net.link i j)
  have hc : ∀ x ∈ A, 0 ≤ c' x ∧ c' x ≤ 1 := fun _ _ => coeff_bounds _ _
  have hd := fun X => a.charge_step s F skip i X hp.1.le hh
  have ne : ∀ X, 0 ≤ Real.exp (-a.cost (a.advance s i X) F skip) := fun _ =>
    (Real.exp_pos _).le
  by_cases mark : i ∈ F ∧ ¬(∀ X, g X i ≤ w i)
  · obtain ⟨hm,hn⟩ := mark
    obtain ⟨hw',h0,h1⟩ := (he hm).resolve_left hn
    have hs : A ⊆ F.erase i := by
      intro x hx
      obtain ⟨hf,hxi,_⟩ := mem_filter.mp hx
      exact mem_erase.mpr ⟨(mem_erase.mp hxi).1,hf⟩
    apply leaf_step_marked hm hs hp.1.le hp.2.1 hc (Real.exp_pos _).le hw ne hg hd _ hw' h0 h1
    intro X x hx
    obtain ⟨hn',hm'⟩ := mem_erase.mp hx
    rw [← mult_eq hm']
    exact hu X x hm' hn'
  · apply leaf_step (show A ⊆ F from filter_subset _ _) hp.1.le hp.2.1 hc
      (Real.exp_pos _).le hw ne hg hd
    intro X x hx
    rw [← mult_eq hx]
    by_cases hx' : x = i
    · subst x
      have hi' : ∀ X, g X i ≤ w i := Classical.byContradiction fun hn => mark ⟨hx,hn⟩
      simpa [mult] using hi' X
    exact hu X x hx hx'

/-- A root uses its outstanding credit divided by its initial weight.
Discarding this factor on its own trial is safe. -/
theorem root_update (hne : x ≠ i)
    (take : ¬skip x (a.net.link i x)) (X : Bool) :
    (a.advance s i X).credit x / a.m x ≤ (s.credit x/a.m x) * a.mult s skip i X x := by
  change a.newCredit s i X x / a.m x ≤ _
  rw [newCredit,if_neg hne]
  by_cases hl : x ∈ s.live
  · by_cases hp : 0 < a.c s (a.net.link i x)
    · rw [if_pos hl,mult, if_pos ⟨mem_erase.mpr ⟨hne,hl⟩,hp,take⟩]
      exact le_of_eq (by ring)
    · have hz : a.c s (a.net.link i x) = 0 :=
        le_antisymm (le_of_not_gt hp) (coeff_bounds _ _).1
      simp [hl,mult,hz,update,Score.factor]
  · simp [hl,mult]

end NTL157.Sweep.Params

#print axioms NTL157.Sweep.Params.φ_cover
#print axioms NTL157.Sweep.Params.φ_step
#print axioms NTL157.Sweep.Params.root_update
