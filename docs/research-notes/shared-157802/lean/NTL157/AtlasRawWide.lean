import NTL157.AtlasRawPhase
import NTL157.ShortResonance

/-! # D4. Large signed pairs with different labels

An actual farther step has denominator strictly below the side length.
Therefore the layout alone makes the integer determinant too small to
wrap modulo the slope prime. Different labels rule out resonance as soon
as the denominator exceeds eight.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine.Design
open Finset NoThreeLine Plane
open scoped Classical

variable {n B M P : ℕ} [Fact M.Prime] [NeZero B] [NeZero P] {E : Type}
    {a : Design n (B*M*P) M E}

namespace Labels
variable (l : Labels a) {x : Grid n} {r s : Fin a.q} {k : Code}
    (hr : a.layout.role (first x k) = r) (hs : a.layout.role (last x k) = s)

omit [NeZero B] [NeZero P] in
theorem limits (hk : k ∈ a.codes x) :
    Short.Primitive n k.1 k.2.1 ∧ k.1 < n ∧ 16*n ≤ M := by
  obtain ⟨d,hd,_,_,_,_,he⟩ := a.mem_codes.mp hk
  have hp := (ht_pos (mem_dirs.mp hd).1).trans_le he.lower
  have h : (k.1:ℤ).natAbs < n :=
    (Nat.le_mul_of_pos_right _ hp).trans_lt (length he.far)
  have ha := a.layout.mesh (a.layout.role x)
  have hb := a.layout.fits (a.layout.role x)
  exact ⟨he.primitive,by omega,by omega⟩

private theorem det_small {b i c y z : ℤ}
    (hc : 1 ≤ c ∧ c ≤ 9) (hy : 1 ≤ y ∧ y ≤ 9) (hz : 1 ≤ z ∧ z ≤ 9)
    (hb : 0 < b) (hi : |i| ≤ b) :
    |b*(c-y)-i*(c-z)| ≤ 16*b := by
  refine (abs_sub _ _).trans ?_
  rw [abs_mul,abs_mul,abs_of_pos hb]
  have h₁ := mul_le_mul_of_nonneg_left (show |c-y| ≤ 8 from abs_le.mpr (by omega)) hb.le
  have h₂ := mul_le_mul hi (show |c-z| ≤ 8 from abs_le.mpr (by omega)) (abs_nonneg _) hb.le
  omega

omit [NeZero B] [NeZero P] in
theorem frequency_ne (h : ∀ j, 1 ≤ l.c j ∧ l.c j ≤ 9)
    (hneq : l.c r ≠ l.c s) (hk : k ∈ a.codes x) (hb : 8 < k.1) :
    l.frequency (a.layout.role x) r s k.1 k.2.1 ≠ 0 := by
  obtain ⟨hp,hn,hM⟩ := limits hk
  have hh (j) : 1 ≤ (l.c j:ℤ) ∧ (l.c j:ℤ) ≤ 9 := by exact_mod_cast h j
  have h₀ := hh (a.layout.role x)
  have h₁ := hh r
  have h₂ := hh s
  let z : ℤ := k.1*((l.c (a.layout.role x):ℤ)-l.c r)-k.2.1*((l.c (a.layout.role x):ℤ)-l.c s)
  have hnz : z ≠ 0 := by
    intro hz
    have := (Short.resonance_gap h₀ h₁ h₂ (by exact_mod_cast hneq)
      hp.pos hp.index hp.reduced hz).1
    omega
  have hlt : z.natAbs < M := by
    have ht : |z| ≤ 16*(k.1:ℤ) := det_small h₀ h₁ h₂ hp.pos hp.bound
    rw [abs_le] at ht
    omega
  simpa only [frequency,z,Int.cast_sub,Int.cast_mul,Int.cast_natCast] using
    Slope.cast_ne_zero hnz hlt

include hr hs in
theorem distinct_wide {F : Type} [Fintype E] [Nonempty E] [Fintype F]
    (d : l.Phase F) (h : ∀ j, 1 ≤ l.c j ∧ l.c j ≤ 9)
    (hneq : l.c r ≠ l.c s) (hk : k ∈ a.codes x) (hb : 8 < k.1) :
    Partner.avg (a.site x) (fun u e => a.codeMean x u e k) =
      (a.site (first x k)).b * (a.site (last x k)).b := by
  obtain ⟨_,hn,hM⟩ := limits hk
  exact l.distinct hr hs d hk (by omega) (l.frequency_ne h hneq hk hb)

end Labels
end NTL157.GridLine.Design

#print axioms NTL157.GridLine.Design.Labels.limits
#print axioms NTL157.GridLine.Design.Labels.frequency_ne
#print axioms NTL157.GridLine.Design.Labels.distinct_wide
