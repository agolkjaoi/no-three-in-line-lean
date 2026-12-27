import NTL157.ProxyActive
import NTL157.ProxyActiveGap

/-! Every retained group with equal predecessor labels is either active
for the joint estimate or identically zero on the pivot window. This
alternative holds for all samples before the short tests are applied. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine.Design.Labels
open Finset NoThreeLine
open scoped Classical

variable {n M P : ℕ} [Fact M.Prime] [NeZero P] {E : Type} [Fintype E]
    {a : Design n (2001*M*P) M E} (l : Labels a) {x : Grid n}
    {role : Fin a.q → Table.Role} (h : a.Parameters role)
    (hU : 2 ≤ a.U) (hM : n^12 ≤ M)

include h hU hM in
theorem common_gap_zero {r s : Fin a.q} {k : Code}
    (hr : a.layout.role (first x k) = r) (hs : a.layout.role (last x k) = s)
    (hk : k ∈ a.keep x) (he : l.c r = l.c s) (h₀ : l.c (a.layout.role x) = l.c r)
    (he' : a.layout.p r = a.layout.p s) (h₀' : a.layout.p (a.layout.role x) = a.layout.p r)
    (hf : l.FormAt r) (hw : M ≤ a.layout.p r ^ 2 * a.layout.k r)
    (hg : k.1 * (2001 * a.layout.p r * a.layout.k r) +
      k.2.1.natAbs * (2001 * a.layout.p s * a.layout.k s) +
      ((k.1:ℤ)-k.2.1).natAbs*(a.site x).radius < 2001*M)
    {u : ZMod (2001*M*P)} (hu : u ∈ (a.site x).window) (e : E) :
    a.codeMean x u e k = 0 := by
  letI := a.prime r
  obtain ⟨hW,hcoeff⟩ := coeff_valid (l.kept_same hr hs h hU hM hk he' hw)
  have hcode := (a.kept hk).1
  obtain ⟨_,h₁,h₂⟩ := limits hcode
  obtain ⟨_,hy,hz⟩ := l.aligned hr hs hcode (by omega)
  have hl := congrArg a.layout.p hr
  have hq := (congrArg a.layout.p hs).trans he'.symm
  obtain ⟨f,hline⟩ := l.on_line h₀' hl hq hf hcode e
  have hleft : l.c (a.layout.role (first x k)) = l.c (a.layout.role x) := by rw [hr,h₀]
  have hright : l.c (a.layout.role (last x k)) = l.c (a.layout.role x) := by rw [hs,h₀,he]
  rw [← l.radius _ hr,← l.radius _ hs] at hg
  rw [l.site_prime x h₀'] at hu
  rw [l.raw_prime h₀' hl hq]
  refine div_eq_zero_iff.mpr (.inl (sum_eq_zero fun V _ => ?_))
  exact Short.common_raw_zero (l.atPrime x h₀') (l.atPrime (first x k) hl)
    (l.atPrime (last x k) hq) hleft hright l.unit l.theta hu e V (vec M k.2.2)
    k.1 k.2.1 hy hz (hline.nonzero f.property hW hcoeff) hg

variable {j : Tag a.q}

include h hU hM in
theorem shared_active_or_zero
    (hc : ∀ i, 1 ≤ l.c i ∧ l.c i ≤ 9) (hj : j ∈ a.groups x)
    (he : l.c j.2.2.1 = l.c j.2.2.2)
    (hprime : a.layout.p j.2.2.1 = a.layout.p j.2.2.2)
    (hpivot : l.c (a.layout.role x) = l.c j.2.2.1 →
      a.layout.p (a.layout.role x) = a.layout.p j.2.2.1)
    (hform : l.FormAt j.2.2.1) (hw : M ≤ a.layout.p j.2.2.1 ^ 2 * a.layout.k j.2.2.1) :
    l.On x j ∨ (∀ u ∈ (a.site x).window, ∀ e, a.portion x j u e = 0) := by
  by_cases hp : l.c (a.layout.role x) = l.c j.2.2.1
  · rcases le_or_gt (2001*M)
      (a.leftTicks j + a.rightTicks j + ((j.1:ℤ)-j.2.1).natAbs*(a.site x).radius) with hg|hg
    · exact Or.inl (l.span_active hj hg)
    right
    intro u hu e
    refine sum_eq_zero fun W hw' => ?_
    obtain ⟨hk,ht⟩ := a.mem_box.mp hw'
    have hy := congrArg (fun i : Tag a.q => i.2.2.1) ht
    have hz := congrArg (fun i : Tag a.q => i.2.2.2) ht
    have h₀ : a.codeMean x u e (j.1,j.2.1,W) = 0 :=
      l.common_gap_zero h hU hM hy hz hk he hp hprime (hpivot hp) hform hw hg hu e
    rw [h₀, zero_sub, max_eq_left]
    exact neg_nonpos.mpr (by unfold Exceptional.unit; positivity)
  · exact Or.inl (l.group_active hc hj (l.shared_freq_ne hj he hp))

theorem local_portion_zero {F : Type} (e : E ≃ ZMod M × F) (d : Short.Batch)
    {f : Proxy a.q M} (hz : ∀ u ∈ (a.site x).window, ∀ t, a.portion x j u t = 0)
    (hf : ∀ z θ, 0 ≤ f j z θ) : a.LocalTest e d x f j := by
  apply a.direct
  intro u hu t _
  rw [hz u hu t]
  exact hf _ _

end NTL157.GridLine.Design.Labels

#print axioms NTL157.GridLine.Design.Labels.common_gap_zero
#print axioms NTL157.GridLine.Design.Labels.shared_active_or_zero
#print axioms NTL157.GridLine.Design.Labels.local_portion_zero
