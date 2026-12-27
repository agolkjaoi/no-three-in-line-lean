import NTL157.AtlasRawCommon

/-! # D4. Different labels on retained codes

On a large pair the exact product excludes every exceptional test. On
a small pair the vector can vanish modulo a prime. In that case only
the slopes matter, and neither nonzero coefficient can contain a label
prime larger than eight.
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

variable {role : Fin a.q → Table.Role}

omit [NeZero B] [NeZero P] in
theorem prime_upper (h : a.Parameters role) (hU : 2 ≤ a.U) (j : Fin a.q) :
    a.layout.p j ≤ n := by
  have hn : 0 < (n:ℝ) := h.root ▸ pow_pos h.positive _
  have ha := (mul_le_mul_of_nonneg_left (Exceptional.mesh_width a h hU j).1
    (Nat.cast_nonneg (α := ℝ) (a.layout.p j))).trans (h.widths j).narrow
  rw [← mul_div_assoc,mul_one,div_le_iff₀ hn,one_mul] at ha
  exact Nat.cast_le.mp ha

private theorem small_coprime {p q : ℕ} (hp : p.Prime) (hq : q.Prime) (hne : p ≠ q)
    (hi : Short.Primitive n k.1 k.2.1) (hl : k.1 < p) (hu : k.1 < q) :
    IsCoprime (k.2.1*q) ((k.1:ℤ)*p) := by
  have h₁ : k.2.1.natAbs.Coprime k.1 := by
    simpa only [Int.isCoprime_iff_gcd_eq_one,Int.gcd_def,Int.natAbs_natCast,
      Nat.Coprime] using hi.reduced.symm
  have h₂ : k.2.1.natAbs.Coprime p := by
    have ha := abs_le.mp hi.bound
    exact (hp.coprime_iff_not_dvd.mpr fun hd =>
      (show k.2.1.natAbs < p by omega).not_ge
        (Nat.le_of_dvd (Int.natAbs_pos.mpr hi.index) hd)).symm
  have h₃ : q.Coprime k.1 :=
    hq.coprime_iff_not_dvd.mpr fun hd => hu.not_ge (Nat.le_of_dvd (by have := hi.pos; omega) hd)
  have h₄ : q.Coprime p :=
    hq.coprime_iff_not_dvd.mpr fun hd => hne ((Nat.prime_dvd_prime_iff_eq hq hp).mp hd).symm
  rw [Int.isCoprime_iff_gcd_eq_one,Int.gcd_def,← Nat.coprime_iff_gcd_eq_one]
  simp only [Int.natAbs_mul,Int.natAbs_natCast,Nat.coprime_mul_iff_left,
    Nat.coprime_mul_iff_right]
  exact ⟨⟨h₁,h₃⟩,h₂,h₄⟩

variable {F : Type} [Fintype E] [Nonempty E] [Fintype F] (d : l.Phase F)
    (h : a.Parameters role) (hc : ∀ j, 1 ≤ l.c j ∧ l.c j ≤ 9)
    (hne : l.c r ≠ l.c s) (hk : k ∈ a.keep x)

include hr hs d h hc hne hk in
theorem kept_wide (hb : 8 < k.1) (j : Fin a.q) : ¬ Exceptional.Bad (a.layout.p j) k :=
  a.kept_cross h hk (l.distinct_wide hr hs d hc hne (a.kept hk).1 hb).le j

variable (hne' : a.layout.p r ≠ a.layout.p s)
    (hp : 8 < a.layout.p r) (hq : 8 < a.layout.p s)

include hr hs d h hc hne hk hne' hp hq in
theorem kept_coprime : IsCoprime (k.2.1 * a.layout.p s) ((k.1:ℤ) * a.layout.p r) := by
  have hu := (limits (a.kept hk).1).1
  by_cases hb : 8 < k.1
  · exact Exceptional.cross_coprime (a.prime r).out (a.prime s).out hne' hu
      (l.kept_wide hr hs d h hc hne hk hb r) (l.kept_wide hr hs d h hc hne hk hb s)
  · exact small_coprime (a.prime r).out (a.prime s).out hne' hu (by omega) (by omega)

include d h hc hne hk hne' hp hq in
theorem kept_cross (hU : 2 ≤ a.U) (hM : n^12 ≤ M)
    (u : ZMod (B*M*P)) (e : E) :
    a.codeMean x u e k ≤ l.cost hr hs (B*M) u e :=
  l.cross hr hs h hU hM (a.kept hk).1 (prime_upper h hU r) (prime_upper h hU s)
    (l.kept_coprime hr hs d h hc hne hk hne' hp hq) u e

end Labels
end NTL157.GridLine.Design

#print axioms NTL157.GridLine.Design.Labels.prime_upper
#print axioms NTL157.GridLine.Design.Labels.kept_wide
#print axioms NTL157.GridLine.Design.Labels.kept_coprime
#print axioms NTL157.GridLine.Design.Labels.kept_cross
