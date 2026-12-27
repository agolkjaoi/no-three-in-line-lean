import NTL157.AnglePlan
import NTL157.AnglePolygon

/-! Angular budgets survive a permutation of charts and finitely many
exceptional slopes in each chart. Each new cut divides the exact
primitive difference before any allowance for upward rounding. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Mirror
open Angle GridLine.Design Finset
open scoped Classical

private theorem root (a b : ℝ) (h : a ≠ 0 ∨ b ≠ 0) :
    ∃ t₀ : ℝ, ∀ t : ℝ, t ≠ t₀ → a*t+b ≠ 0 := by
  by_cases ha : a = 0
  · have hb := h.resolve_left (not_not.mpr ha)
    exact ⟨0,fun _ _ => by simpa only [ha,zero_mul,zero_add] using hb⟩
  refine ⟨-b/a,fun t ht he => ht ((eq_div_iff ha).mpr ?_)⟩
  linarith only [he]

/-- Parallel directions for a nonconstant affine clock require at most
one exceptional slope in each chart. -/
theorem bad_slope (f : AffineKey) (hf : f.X ≠ 0 ∨ f.Y ≠ 0)
    (z : ℝ × ℝ) (c : Chart) :
    ∃ t₀ : ℝ, ∀ t : ℝ, t ≠ t₀ →
      evalKey f (rayAt z c t 1) ≠ evalKey f (rayAt z c t 0) := by
  let u : ℝ := if c.2 then -1 else 1
  have hu : u ≠ 0 := by unfold u; split <;> norm_num
  have h : f.X*u ≠ 0 ∨ f.Y ≠ 0 := hf.imp_left fun e => mul_ne_zero e hu
  by_cases hc : c.1 = true
  · obtain ⟨t₀,ht⟩ := root f.Y (f.X*u) h.symm
    refine ⟨t₀,fun t hn he => ht t hn ?_⟩
    simp only [evalKey,rayAt,hc,if_true] at he
    unfold u
    linarith only [he]
  · obtain ⟨t₀,ht⟩ := root (f.X*u) f.Y h
    refine ⟨t₀,fun t hn he => ht t hn ?_⟩
    simp only [evalKey,rayAt,if_neg hc] at he
    unfold u
    linarith only [he]

/-- A quadratic bound may have a finite set of holes in an open bin. -/
theorem punctured_leaf {H : ℝ → ℝ} {l r a b c C : ℝ} (s : Finset ℝ)
    (lt : l < r) (bound : ∀ t, l < t → t < r → t ∉ s → H t ≤ Slack.quad a b c t)
    (cost : Slack.primitive a b c r - Slack.primitive a b c l ≤ C) :
    Bins H l r C := by
  induction s using Finset.induction_on generalizing l r C with
  | empty => exact Bins.leaf lt (fun t hl hr => bound t hl hr (notMem_empty t)) cost
  | @insert x s _ ih =>
    have cut (t : ℝ) (hl : l < t) (hr : t < r) (hne : t ≠ x) (ht : t ∉ s) :
        H t ≤ Slack.quad a b c t :=
      bound t hl hr fun hm => (mem_insert.mp hm).elim hne ht
    by_cases hx : l < x ∧ x < r
    · refine Bins.split
        (ih hx.1 (fun t hl hr => cut t hl (hr.trans hx.2) hr.ne) le_rfl)
        (ih hx.2 (fun t hl hr => cut t (hx.1.trans hl) hr hl.ne') le_rfl) ?_
      linarith only [cost]
    · refine ih lt (fun t hl hr => cut t hl hr ?_) cost
      rintro rfl
      exact hx ⟨hl,hr⟩

/-- Rebuild the tree retaining every old cost. -/
theorem punctured_bins {H H' : ℝ → ℝ} {l r C : ℝ} (s : Finset ℝ)
    (he : ∀ t, t ∉ s → H t ≤ H' t) (h : Bins H' l r C) : Bins H l r C := by
  induction h with
  | leaf lt hb hc =>
    exact punctured_leaf s lt (fun t hl hr ht => (he t ht).trans (hb t hl hr)) hc
  | split _ _ hc il ir => exact Bins.split il ir hc

theorem transfer (v : Table.Role) (J J' : Chart → Table.Role → ℝ → ℝ)
    (e : Chart ≃ Chart) (s : Chart → Finset ℝ)
    (he : ∀ c t, t ∉ s c → ∀ i, J c i t = J' (e c) i t)
    (h : Budget v J') : Budget v J := by
  obtain ⟨C,hc,ht⟩ := h
  refine ⟨fun c => C (e c),fun c => punctured_bins (s c) ?_ (hc (e c)),?_⟩
  · intro t hs
    simp only [roleEnergy,he c t hs,le_refl]
  · exact (e.sum_comp C).le.trans ht

end NTL157.Mirror

#print axioms NTL157.Mirror.bad_slope
#print axioms NTL157.Mirror.punctured_leaf
#print axioms NTL157.Mirror.punctured_bins
#print axioms NTL157.Mirror.transfer
