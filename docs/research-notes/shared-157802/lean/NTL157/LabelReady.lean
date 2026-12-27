import NTL157.ProxyPhase
import NTL157.ProxyBox
import NTL157.AtlasRawZeroCommon

/-! A common form at every board point, independent of the phase.
Each role may split off its own coordinate from the auxiliary draw.
Roles with the same label need no independence from each other. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine.Design.Labels
open Finset NoThreeLine
open scoped Classical

variable {n M P : ℕ} [Fact M.Prime] [NeZero P] {E F : Type}
    {a : Design n (2001*M*P) M E} (l : Labels a)
    {x : Grid n} {k : Code} {role : Fin a.q → Table.Role}
variable (d : l.Phase F) {j : Tag a.q}

def Everywhere (r : Fin a.q) : Prop :=
  letI := a.prime r
  ∃ (A : Type) (_ : Fintype A) (g : F ≃ A × Four.GoodForm (a.layout.p r)),
    ∀ (t : E) (y : Grid n),
      ZMod.castHom (l.divides r) (ZMod (a.layout.p r)) (l.quad y t) =
        Excess.eval (g (d.split t).2).2.val (pos (a.layout.p r) y)

omit [NeZero P] in
theorem formAt_of_everywhere {r : Fin a.q} (h : l.Everywhere d r) : l.FormAt r := by
  letI := a.prime r
  obtain ⟨A,_,g,hg⟩ := h
  exact fun t => ⟨(g (d.split t).2).2,fun y _ => hg t y⟩

structure Ready (role : Fin a.q → Table.Role) : Prop extends a.Parameters role where
  mesh : n^12 ≤ M
  labels : ∀ r, 1 ≤ l.c r ∧ l.c r ≤ 9
  periods : ∀ r s, l.c r = l.c s ↔ a.layout.p r = a.layout.p s
  wide : ∀ r, M ≤ a.layout.p r ^ 2 * a.layout.k r
  scale : 2049 ≤ a.U^12 * Partner.accuracy^2
  primes : ∀ r, 1 ≤ a.layout.p r * Partner.accuracy^2
  formsAll : ∀ r, l.Everywhere d r

variable {l d}

omit [NeZero P] in
theorem Ready.big (h : l.Ready d role) : 2 ≤ a.U := by
  by_contra! hw
  have hu := pow_le_pow_left₀ h.positive.le hw.le 12
  have he := h.scale
  unfold Partner.accuracy at he
  linarith only [hu,he]

omit [NeZero P] in
theorem Ready.grows (h : l.Ready d role) (r : Fin a.q) : (10:ℝ)^46 ≤ a.layout.p r := by
  have hp := h.primes r
  unfold Partner.accuracy at hp
  linarith only [hp]

omit [NeZero P] in
theorem Ready.eight (h : l.Ready d role) (r : Fin a.q) : 8 < a.layout.p r := by
  have : (8:ℝ) < a.layout.p r := lt_of_lt_of_le (by norm_num) (h.grows r)
  exact_mod_cast this

end NTL157.GridLine.Design.Labels

#print axioms NTL157.GridLine.Design.Labels.formAt_of_everywhere
#print axioms NTL157.GridLine.Design.Labels.Ready.big
#print axioms NTL157.GridLine.Design.Labels.Ready.grows
#print axioms NTL157.GridLine.Design.Labels.Ready.eight
