import NTL157.AngleRule

/-! Split a quadratic at finitely many prescribed test slopes. Interval
endpoints may be shared or degenerate. Only interior nodes are sampled. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Angle
open NoThreeLine GridLine Finset
open scoped Classical

variable {s : Finset ℝ} {l r x : ℝ} {A B : Rule}

def nodes (l r : ℝ) : Rule where
  eval := Slack.sample l r
  add f g := by unfold Slack.sample; ring
  scale c f := by unfold Slack.sample; ring

theorem nodes_mono (hl : l < r) (f g : ℝ → ℝ)
    (h : ∀ t, l < t → t < r → f t ≤ g t) :
    (nodes l r).eval f ≤ (nodes l r).eval g := by
  obtain ⟨ha,hb,hc,hd,he,_⟩ := Slack.nodes hl
  exact add_le_add (mul_le_mul_of_nonneg_left (h _ ha (hb.trans hc)) hd.le)
    (mul_le_mul_of_nonneg_left (h _ (ha.trans hb) hc) he.le)

theorem nodes_empty (hl : l < r) : Samples ∅ l r (nodes l r) := by
  refine ⟨nodes_mono hl,?_⟩
  intro a b ca cb
  have hn : 0 ≤ (nodes l r).eval (cover a b) :=
    (nodes l r).zero.symm.le.trans (nodes_mono hl _ _ fun _ _ _ =>
      by unfold cover; split <;> norm_num)
  rcases le_or_gt (min r b) (max l a) with he|he
  · exact (sub_nonpos.mpr he).trans hn
  have ha : a ≤ l := le_of_not_gt fun h =>
    notMem_empty _ (ca h ((le_max_right _ _).trans_lt (he.trans_le (min_le_left _ _))))
  have hb : r ≤ b := le_of_not_gt fun h =>
    notMem_empty _ (cb ((le_max_left _ _).trans_lt (he.trans_le (min_le_right _ _))) h)
  obtain ⟨h₁,h₂,h₃,_,_,eq⟩ := Slack.nodes hl
  change _ ≤ Slack.sample _ _ _
  unfold Slack.sample cover
  rw [min_eq_left hb,max_eq_left ha,if_pos ⟨ha.trans h₁.le,(h₂.trans h₃).le.trans hb⟩,
    if_pos ⟨ha.trans (h₁.trans h₂).le,h₃.le.trans hb⟩,mul_one,mul_one,eq]

theorem Samples.inserted (ha : Samples s l r A) (hx : ¬(l < x ∧ x < r)) :
    Samples (insert x s) l r A := by
  have hcut (a) (h : Cut (insert x s) l r a) : Cut s l r a := by
    intro hl hr
    rcases mem_insert.mp (h hl hr) with rfl|h₁
    · exact (hx ⟨hl,hr⟩).elim
    · exact h₁
  exact ⟨ha.mono,fun a b h₁ h₂ => ha.span a b (hcut a h₁) (hcut b h₂)⟩

theorem refine_quad (s : Finset ℝ) (a b c : ℝ) (hl : l < r) :
    ∃ A, Samples s l r A ∧ A.eval (Slack.quad a b c) =
      Slack.primitive a b c r - Slack.primitive a b c l := by
  induction s using Finset.induction_on generalizing l r with
  | empty => exact ⟨nodes l r,nodes_empty hl,Slack.two_nodes a b c l r⟩
  | @insert x s _ ih =>
    by_cases hx : l < x ∧ x < r
    · obtain ⟨A,ha,ea⟩ := ih hx.1
      obtain ⟨B,hb,eb⟩ := ih hx.2
      refine ⟨join A B,(ha.inserted (x := x) (by simp)).joined
        (hb.inserted (by simp)) hx.1 hx.2,?_⟩
      change A.eval _ + B.eval _ = _
      rw [ea,eb]
      ring
    · obtain ⟨A,ha,ea⟩ := ih hl
      exact ⟨A,ha.inserted hx,ea⟩

end NTL157.Angle

#print axioms NTL157.Angle.nodes_empty
#print axioms NTL157.Angle.refine_quad
