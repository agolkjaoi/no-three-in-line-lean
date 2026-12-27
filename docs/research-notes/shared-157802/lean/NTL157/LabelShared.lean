import NTL157.AtlasLiftBox
import NTL157.LabelPrice

/-! Every active shared group satisfies the local comparison.
The offset supplied to the box estimate ignores the form coordinate. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine.Design.Labels
open Finset NoThreeLine
open scoped Classical

variable {n M P : ℕ} [Fact M.Prime] [NeZero P] {E F : Type}
    {a : Design n (2001*M*P) M E} (l : Labels a)
    {x : Grid n} {k : Code} {role : Fin a.q → Table.Role}
variable (d : l.Phase F) {j : Tag a.q}

open Partner
variable {b : Short.Batch}

omit [NeZero P] in
theorem phase_arg (x : Grid n) (j : Tag a.q) (z : ℤ) (θ : ZMod M) :
    arg 2001 ((M:ℤ)*(l.phases x j).offset j.1 j.2.1) ((j.1:ℤ)-j.2.1)
      ((l.phases x j).freq j.1 j.2.1) z θ =
      (l.phases x j).phase j.1 j.2.1 z θ := by
  unfold arg Short.Triple.phase
  push_cast
  ring

omit [NeZero P] in
theorem left_div (a : Design n (2001*M*P) M E) (j : Tag a.q) :
    2001 ∣ a.leftTicks j :=
  dvd_mul_of_dvd_right (dvd_mul_of_dvd_left (dvd_mul_right _ _) _) _

variable [Fintype E]

theorem shared_local (h : l.Ready d role) (hj : j ∈ a.groups x)
    (hs : l.c j.2.2.1 = l.c j.2.2.2) (hon : l.On x j) (hskip : ¬l.Skip x b j) :
    a.LocalTest d.split b x (l.prices x b) j := by
  letI := a.prime j.2.2.1
  have he := (h.periods _ _).mp hs
  have hi := (group_limits hj).1.index
  have hr : 0 < a.rightTicks j := Nat.mul_pos (Int.natAbs_pos.mpr hi)
    (Nat.mul_pos (Nat.mul_pos (by decide) (a.layout.pos _)) (a.layout.ticks _))
  obtain ⟨A,fa,g,hg⟩ := h.formsAll j.2.2.1
  have box := l.actual_box h.toParameters h.big h.mesh hj he (h.wide _) h.scale (h.primes _) hr
  refine a.shared_test d.split b (C := (M:ℤ)*(l.phases x j).offset j.1 j.2.1)
    h.toParameters (by decide : 0 < 2001) (left_div a j) hon box g
    (fun u θ _ => l.carry x j u θ) ?_ ?_
  · intro u hu t _ W hW
    rw [l.phase_arg]
    exact l.box_lift d h.toParameters h.big h.mesh hs he hu t hW _ (hg t)
  · intro z θ
    rw [l.phase_arg]
    exact l.price_le hskip z θ

end NTL157.GridLine.Design.Labels

#print axioms NTL157.GridLine.Design.Labels.phase_arg
#print axioms NTL157.GridLine.Design.Labels.left_div
#print axioms NTL157.GridLine.Design.Labels.shared_local
