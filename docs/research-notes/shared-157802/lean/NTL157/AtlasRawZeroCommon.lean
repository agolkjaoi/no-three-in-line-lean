import NTL157.AtlasRawForm
import NTL157.AtlasRawZero

/-! # D4. Clear samples also eliminate the common-label short groups

Here only retained codes are considered. The first radius and the
pointwise mesh bound pay for excluded codes. For every retained vector,
the anisotropic quadratic value survives at the common label prime.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine.Design
open Finset NoThreeLine Plane
open scoped Classical

variable {n M P : ℕ} [Fact M.Prime] [NeZero P] {E : Type}
    {a : Design n (2001*M*P) M E}

namespace Labels
variable (l : Labels a) {x : Grid n} {r s : Fin a.q} {k : Code}
    (hr : a.layout.role (first x k) = r) (hs : a.layout.role (last x k) = s)

/-- All labels coincide. Widths and roles may still differ. -/
structure CommonRange (x : Grid n) (r s : Fin a.q) (b : ℕ) (t : Short.Triple) : Prop where
  pivot : t.c = l.c (a.layout.role x)
  left : t.x = l.c r
  right : t.y = l.c s
  near : 2001 * a.layout.p r * a.layout.k r ≤ t.W
  far : 2001 * a.layout.p s * a.layout.k s ≤ t.W
  short : b ≤ t.J
  same : t.x = t.y ∧ t.c = t.x
  pivot_eq : a.layout.p (a.layout.role x) = a.layout.p r
  period_eq : a.layout.p r = a.layout.p s

variable [Fintype E] {role : Fin a.q → Table.Role}
    (h : a.Parameters role) (hU : 2 ≤ a.U) (hM : n^12 ≤ M)
    {u : ZMod (2001*M*P)} {e : E} {t : Short.Triple}
    (hf : l.FormAt r) (hw : M ≤ a.layout.p r ^ 2 * a.layout.k r)

include h hU hM hr hs hf hw in
theorem common_zero (hk : k ∈ a.keep x) (ht : l.CommonRange x r s k.1 t)
    (hu : u ∈ (a.site x).window) (hc : t.Clear ((a.site x).signed u) (l.theta e)) :
    a.codeMean x u e k = 0 := by
  letI := a.prime r
  have he := l.kept_same hr hs h hU hM hk ht.period_eq hw
  obtain ⟨hW,hcoeff⟩ := coeff_valid he
  have h₀ := (a.kept hk).1
  obtain ⟨hp,h₁,h₂⟩ := limits h₀
  obtain ⟨_,hy,hz⟩ := l.aligned hr hs h₀ (by omega)
  have hprim : Short.Primitive t.J k.1 k.2.1 :=
    ⟨hp.pos,Int.ofNat_le.mpr ht.short,hp.index,hp.bound,hp.distinct,hp.reduced⟩
  have hl := congrArg a.layout.p hr
  have hq := (congrArg a.layout.p hs).trans ht.period_eq.symm
  obtain ⟨f,hline⟩ := l.on_line ht.pivot_eq hl hq hf h₀ e
  have hnear : (l.atPrime (first x k) hl).radius ≤ t.W :=
    (l.radius _ hr).trans_le ht.near
  have hfar : (l.atPrime (last x k) hq).radius ≤ t.W :=
    (l.radius _ hs).trans_le ht.far
  have hleft : t.x = l.c (a.layout.role (first x k)) := by rw [hr]; exact ht.left
  have hright : t.y = l.c (a.layout.role (last x k)) := by rw [hs]; exact ht.right
  rw [l.site_prime x ht.pivot_eq] at hu hc
  rw [l.raw_prime ht.pivot_eq hl hq]
  refine div_eq_zero_iff.mpr (.inl (sum_eq_zero fun V _ => ?_))
  exact t.anisotropic_mass_zero (l.atPrime x ht.pivot_eq) (l.atPrime (first x k) hl)
    (l.atPrime (last x k) hq) ht.pivot hleft hright hnear hfar l.unit l.theta hu
    e V (vec M k.2.2) k.1 k.2.1 hy hz ht.same hprim hc hline f.property hW hcoeff

variable {j : Tag a.q}
    (hform : l.FormAt j.2.2.1)
    (hwin : M ≤ a.layout.p j.2.2.1 ^ 2 * a.layout.k j.2.2.1)

include h hU hM hform hwin in
theorem common_portion_zero (ht : l.CommonRange x j.2.2.1 j.2.2.2 j.1 t)
    (hu : u ∈ (a.site x).window) (hc : t.Clear ((a.site x).signed u) (l.theta e)) :
    a.portion x j u e = 0 := by
  refine sum_eq_zero fun W hw' => ?_
  obtain ⟨hk,he⟩ := a.mem_box.mp hw'
  have hy := congrArg (fun i : Tag a.q => i.2.2.1) he
  have hz := congrArg (fun i : Tag a.q => i.2.2.2) he
  have h₀ : a.codeMean x u e (j.1,j.2.1,W) = 0 :=
    l.common_zero hy hz h hU hM hform hwin hk ht hu hc
  rw [h₀, zero_sub, max_eq_left]
  exact neg_nonpos.mpr (by unfold Exceptional.unit; positivity)

include h hU hM hform hwin in
theorem local_common_zero {F : Type} (p : l.Phase F)
    {d : Short.Batch} {f : Proxy a.q M} (i : Fin d.m)
    (ht : l.CommonRange x j.2.2.1 j.2.2.2 j.1 (d.triple i))
    (hzero : ∀ z θ, f j z θ = 0) :
    a.LocalTest p.split d x f j := by
  apply a.direct
  intro u hu e hc
  have hl : (d.triple i).Clear ((a.site x).signed u) (l.theta e) := by
    rw [p.value]
    exact hc i
  rw [l.common_portion_zero h hU hM hform hwin ht hu hl,hzero]

end Labels
end NTL157.GridLine.Design

#print axioms NTL157.GridLine.Design.Labels.common_zero
#print axioms NTL157.GridLine.Design.Labels.common_portion_zero
#print axioms NTL157.GridLine.Design.Labels.local_common_zero
