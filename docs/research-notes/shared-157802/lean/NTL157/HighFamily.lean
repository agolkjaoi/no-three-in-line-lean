import NTL157.PivotRole
import NTL157.Mark

/-!
Testing an arbitrary family of high lines on the original draw. The
same family yields a whole-line load cap and a pointwise cover of every
mark at a passing pivot.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.LowRole.Layout
open Finset Four Plane Mark
open scoped Classical

variable {J E : Type} {M n L q : ℕ} [Fact M.Prime] [NeZero L] {C W U Y Z : ℝ}
    {site : J → Site L E (ZMod M)} {ℓ : ZMod M →+ ZMod L}
    (a : Layout site ℓ n q C (W*U^112)) (Γ : Finset (Finset J))

def overload (x : J) (o : Plane.Draw L E (ZMod M)) : Prop :=
  ∃ S ∈ Γ, x ∈ S ∧ 4*a.m (a.role x) <
    (passes S a.role (fun j => 0 < (site j).mass ℓ o) (a.role x)).card

theorem retained (hu : 0 < U) (hc : 0 < C) (size : U^128 = (n:ℝ)) (hw : W ≤ U^15)
    (o : Plane.Draw L E (ZMod M)) (f : J → ℝ)
    (nn : ∀ j, 0 ≤ f j) (raw : ∀ j, f j ≤ (site j).mass ℓ o)
    (keep : ∀ j, 0 < f j → ¬a.overload Γ j o) {S : Finset J} (hS : S ∈ Γ) :
    (∑ j ∈ S, f j) ≤ 4*q*C/U := by
  apply le_trans _ (a.sum_allow hu hc size hw)
  refine cap S a.role a.m a.allow (fun j => 0 < (site j).mass ℓ o) f
    (a.allow_nonneg hc) (fun j _ => nn j) ?_ (fun j _ hp => hp.trans_le (raw j)) ?_
  · intro j _ _
    apply (raw j).trans
    rw [Site.raw_formula]
    split
    · exact a.site_allow j
    · exact a.allow_nonneg hc _
  · intro j hj hp
    exact le_of_not_gt fun h => keep j hp ⟨S,hS,hj,h⟩

private theorem pass_iff {R : Type} {S : Finset J} {role : J → R} {f : J → Prop}
    {r : R} {j : J} :
    j ∈ passes S role f r ↔ j ∈ S ∧ role j = r ∧ f j := by
  simp only [passes, mem_filter]

variable (r : Fin q) [Fact (a.p r).Prime]

/-- A geometric map of every incident line into one of the segments.
Only members of the pivot role need to be mapped. -/
structure View (x : J) where
  data : a.FormData r
  ι : Type
  D : ℕ → Finset ι
  s : ℕ → ι → Segment (a.p r) M
  count : ∀ h ∈ Ioc (boundary U) n, (D h).card ≤ 8*h
  span : ∀ h ∈ Ioc (boundary U) n, ∀ i ∈ D h, (s h i).N*h ≤ n
  trace : ∀ S ∈ Γ, x ∈ S → ∃ h ∈ Ioc (boundary U) n, ∃ i ∈ D h, ∃ j : J → ℤ,
    Set.InjOn j ↑(S.filter fun y => a.role y = r) ∧
    ∀ y ∈ S, a.role y = r → j y ∈ (s h i).I ∧
      (site y).pos - (site x).pos =
        ((j y:ZMod M)*(s h i).D.1,(j y:ZMod M)*(s h i).D.2) ∧
      data.pos y = ((data.pos x).1+j y*(s h i).v.1, (data.pos x).2+j y*(s h i).v.2)

structure Widths (Y Z : ℝ) : Prop where
  odd : 2 < a.p r
  narrow : (a.p r:ℝ)*((a.k r:ℝ)/M) ≤ 1
  fits : 4*a.k r ≤ M
  gap : (a.p r:ℝ)*((a.p r:ℝ)*(1/a.P r)) ≤ Y*U^8
  ratio : (a.P r/a.p r)^2 ≤ Z*U^112

theorem cover {x : J} (hx : a.role x = r)
    (v : a.View Γ r x) (w : a.Widths r Y Z) (hs : n < M)
    {u : ZMod L} (hu : u ∈ (site x).window) {bad : E → Point M → Prop}
    (dom : ∀ e V, bad e V → a.overload Γ x (((site x).atPivot ℓ).symm (u,e,V))) :
    Covered n M U Y Z bad := by
  obtain ⟨t,ht,he⟩ := a.tick r hx hu
  let A := a.draw r v.data x t ht
  refine ⟨a.p r, inferInstance, v.data.F, v.data.finite, v.data.factor,
    v.ι, v.D, v.s, (fun _ => A), a.P r, a.P_pos r, v.count, v.span, ?_, w.gap, w.ratio, ?_⟩
  · intro _
    have hm := a.mesh r
    have hreg : Regime (a.p r) M n (a.k r) :=
      ⟨w.odd, hs, a.ticks r, w.narrow, by omega⟩
    exact ⟨hreg, hm, w.fits, by change (a.k r:ℝ)/M = 1/a.P r; simp [P]⟩
  · intro e V h
    obtain ⟨S,hS,hxS,over⟩ := dom e V h
    rw [hx] at over
    obtain ⟨h,hh,i,hi,j,inj,trace⟩ := v.trace S hS hxS
    refine ⟨h,hh,i,hi,over.trans_le ?_⟩
    apply card_le_card_of_injOn j
    · intro y hy
      obtain ⟨hy,hr,hp⟩ := pass_iff.mp hy
      obtain ⟨hm,hd,hv⟩ := trace y hy hr
      exact mem_filter.mpr ⟨hm, a.role_hit r v.data hx hr he e V (v.s h i) (j y) hd hv hp⟩
    · refine inj.mono ?_
      intro y hy
      obtain ⟨hy,hr,_⟩ := pass_iff.mp hy
      exact mem_filter.mpr ⟨hy,hr⟩

end NTL157.LowRole.Layout

#print axioms NTL157.LowRole.Layout.retained
#print axioms NTL157.LowRole.Layout.cover
