import NTL157.AngleQuad

/-! A finite angular certificate. Each bin bounds the integrand only
on its open interior. The partition may change with the pivot. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Angle
open NoThreeLine GridLine Finset
open scoped Classical

inductive Bins (H : ℝ → ℝ) : ℝ → ℝ → ℝ → Prop
  | leaf {l r a b c C : ℝ} (lt : l < r)
      (bound : ∀ t, l < t → t < r → H t ≤ Slack.quad a b c t)
      (cost : Slack.primitive a b c r - Slack.primitive a b c l ≤ C) :
      Bins H l r C
  | split {l x r C D E : ℝ} (left : Bins H l x C) (right : Bins H x r D)
      (cost : C + D ≤ E) : Bins H l r E

variable {H : ℝ → ℝ} {l r C : ℝ}

theorem Bins.lt (h : Bins H l r C) : l < r := by
  induction h with
  | leaf h _ _ => exact h
  | split _ _ _ hl hr => exact hl.trans hr

theorem Bins.refine (h : Bins H l r C) (s : Finset ℝ) :
    ∃ A, Samples s l r A ∧ A.eval H ≤ C := by
  induction h with
  | @leaf l r a b c B lt hb hc =>
    obtain ⟨A,ha,he⟩ := refine_quad s a b c lt
    exact ⟨A,ha,(ha.mono _ _ hb).trans (he.le.trans hc)⟩
  | split left right cost ih₁ ih₂ =>
    obtain ⟨A,ha,ea⟩ := ih₁
    obtain ⟨B,hb,eb⟩ := ih₂
    exact ⟨join A B,ha.joined hb left.lt right.lt,(add_le_add ea eb).trans cost⟩

end NTL157.Angle

#print axioms NTL157.Angle.Bins.lt
#print axioms NTL157.Angle.Bins.refine
