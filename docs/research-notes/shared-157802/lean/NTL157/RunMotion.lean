import NTL157.RunSlice
import NTL157.RunScale

/-! One rule per ordered pair of roles. Its allowable error in units
of the phase grid is A times the larger of the two p*k widths. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine.Design
open Finset NoThreeLine
open scoped Classical

variable {n M P u : ℕ} [Fact M.Prime] {E : Type}
    {a : Design n (2001*M*P) M E} {x : Grid n}

structure Motion (q : ℕ) where
  A : Fin q × Fin q → ℕ
  Q : ℕ
  cutoff : ℕ
  η : ℝ
  T : ℝ

namespace Motion
variable (m : Motion a.q) (l : a.Labels) (x : Grid n)
    (t : Fin a.q × Fin a.q)

def edge {q : ℕ} (m : Motion q) (t : Fin q × Fin q) := 2*m.Q*m.A t

def rule : Shift.Rule :=
  (l.phases x (0,0,t)).rule M m.Q (m.A t)
    (m.A t * max (a.layout.p t.1*a.layout.k t.1) (a.layout.p t.2*a.layout.k t.2))

structure Valid (g : Cuts a.q) (u : ℕ) : Prop where
  cuts : g.Good n
  short : l.ShortTests x g.J
  sieve : 0 < m.cutoff
  divisible : ∀ j : ℕ, 0 < j → j ≤ m.cutoff → j ∣ m.Q
  moves : ∀ t, 0 < m.A t
  minError : 0 < m.η
  maxError : m.η ≤ 1
  level : 0 < m.T
  checks : ∀ t, (m.rule l x t).Check M (a.site x).radius m.T
  relative : ∀ t, 64*(m.edge t:ℝ)*g.D ≤ m.η*((g.B t:ℝ)+1)
  enough : 64 ≤ m.η*m.cutoff
  padding : m.η*(2*(u:ℝ)^2) ≤ 1/10^16
  fee : 441*(15/m.T) ≤ tol^2/432

theorem width (hq : 0 < m.Q) :
    2*((m.rule l x t).B * (m.rule l x t).r) ≤
      m.edge t * max (2001*a.layout.p t.1*a.layout.k t.1)
        (2001*a.layout.p t.2*a.layout.k t.2) := by
  simp only [rule,Short.Triple.rule,edge,mul_assoc,← mul_max_of_nonneg _ _ (Nat.zero_le 2001)]
  have h : m.A t ≤ m.Q*m.A t := Nat.le_mul_of_pos_left _ hq
  let v := max (a.layout.p t.1*a.layout.k t.1) (a.layout.p t.2*a.layout.k t.2)
  calc
    _ = m.A t * (2*2001*v) := by dsimp [v]; ring
    _ ≤ (m.Q*m.A t) * (2*2001*v) := Nat.mul_le_mul_right _ h
    _ = _ := by dsimp [v]; ring

end Motion

end NTL157.GridLine.Design

#print axioms NTL157.GridLine.Design.Motion.width
