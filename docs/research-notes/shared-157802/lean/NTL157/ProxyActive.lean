import NTL157.ProxyPhase
import NTL157.ProxyBox

/-! Activity of a role group for the joint average. A nonzero frequency
of an actual group cannot wrap. If it vanishes, activity only requires
the two windows and the shifted pivot to reach one full period. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine.Design
open Finset NoThreeLine
open scoped Classical

variable {n M P : ℕ} [Fact M.Prime] {E : Type} (a : Design n (2001*M*P) M E)

def leftTicks (j : Tag a.q) :=
  j.1 * (2001 * a.layout.p j.2.2.1 * a.layout.k j.2.2.1)

def rightTicks (j : Tag a.q) :=
  j.2.1.natAbs * (2001 * a.layout.p j.2.2.2 * a.layout.k j.2.2.2)

namespace Labels
variable {a} (l : Labels a) {x : Grid n} {j : Tag a.q}

def On (x : Grid n) (j : Tag a.q) :=
  Partner.Active 2001 M (a.site x).radius (a.leftTicks j) (a.rightTicks j)
    ((j.1:ℤ)-j.2.1) ((l.phases x j).freq j.1 j.2.1)

variable [NeZero P] [Fintype E]

theorem group_limits (hj : j ∈ a.groups x) :
    Short.Primitive n j.1 j.2.1 ∧ j.1 < n ∧ 16*n ≤ M := by
  obtain ⟨c,hc,rfl⟩ := mem_image.mp hj
  exact limits (a.kept hc).1

theorem group_nodiv (hc : ∀ i, 1 ≤ l.c i ∧ l.c i ≤ 9) (hj : j ∈ a.groups x)
    (hne : (l.phases x j).freq j.1 j.2.1 ≠ 0) :
    ¬ (M:ℤ) ∣ (l.phases x j).freq j.1 j.2.1 := by
  obtain ⟨hp,hb,hM⟩ := group_limits hj
  have small (r) : |(l.c (a.layout.role x):ℤ)-l.c r| ≤ 8 := by
    have := hc (a.layout.role x)
    have := hc r
    exact abs_le.mpr (by omega)
  have h : |(l.phases x j).freq j.1 j.2.1| ≤ 16*(j.1:ℤ) := by
    simp only [Short.Triple.freq,phases]
    refine (abs_sub _ _).trans ?_
    rw [abs_mul,abs_mul,abs_of_pos hp.pos]
    have h₁ := mul_le_mul_of_nonneg_left (small j.2.2.1) hp.pos.le
    have h₂ := mul_le_mul hp.bound (small j.2.2.2) (abs_nonneg _) hp.pos.le
    omega
  intro hd
  rw [abs_le] at h
  exact hne (Int.eq_zero_of_dvd_of_natAbs_lt_natAbs hd (by omega))

theorem group_active (hc : ∀ i, 1 ≤ l.c i ∧ l.c i ≤ 9) (hj : j ∈ a.groups x)
    (hne : (l.phases x j).freq j.1 j.2.1 ≠ 0) : l.On x j :=
  Or.inl (l.group_nodiv hc hj hne)

theorem shared_freq_ne (hj : j ∈ a.groups x) (he : l.c j.2.2.1 = l.c j.2.2.2)
    (hp : l.c (a.layout.role x) ≠ l.c j.2.2.1) :
    (l.phases x j).freq j.1 j.2.1 ≠ 0 := by
  simp only [Short.Triple.freq,phases,← he,← sub_mul]
  exact mul_ne_zero (group_limits hj).1.gap.1.ne'
    (sub_ne_zero.mpr (by exact_mod_cast hp))

theorem group_gap (hj : j ∈ a.groups x) :
    (j.1:ℤ)-j.2.1 ≠ 0 ∧ ((j.1:ℤ)-j.2.1).natAbs ≤ a.leftTicks j + a.rightTicks j := by
  refine ⟨(group_limits hj).1.gap.1.ne',?_⟩
  have hw (r : Fin a.q) : 0 < 2001 * a.layout.p r * a.layout.k r :=
    Nat.mul_pos (Nat.mul_pos (by decide) (a.layout.pos r)) (a.layout.ticks r)
  exact le_trans (show ((j.1:ℤ)-j.2.1).natAbs ≤ j.1 + j.2.1.natAbs by omega)
    (Nat.add_le_add (Nat.le_mul_of_pos_right _ (hw _)) (Nat.le_mul_of_pos_right _ (hw _)))

theorem span_active (hj : j ∈ a.groups x)
    (hg : 2001*M ≤ a.leftTicks j + a.rightTicks j + ((j.1:ℤ)-j.2.1).natAbs*(a.site x).radius) :
    l.On x j :=
  Or.inr ⟨(group_gap hj).1,(group_gap hj).2,hg⟩

end Labels
end NTL157.GridLine.Design

#print axioms NTL157.GridLine.Design.Labels.group_limits
#print axioms NTL157.GridLine.Design.Labels.group_nodiv
#print axioms NTL157.GridLine.Design.Labels.group_active
#print axioms NTL157.GridLine.Design.Labels.shared_freq_ne
#print axioms NTL157.GridLine.Design.Labels.group_gap
#print axioms NTL157.GridLine.Design.Labels.span_active
