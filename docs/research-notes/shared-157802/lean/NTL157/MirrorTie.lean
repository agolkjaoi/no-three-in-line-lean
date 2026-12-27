import NTL157.AnglePlan
import NTL157.AngleLength
import Mathlib.Topology.Algebra.Ring.Real

/-! For a transverse clock gradient, translate both radial witnesses by
the same small signed amount. Their distance stays unchanged and the
clock value at both points drops strictly. Openness suffices. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Mirror
open Angle GridLine.Design

variable (z : ℝ × ℝ) (c : Chart) (t : ℝ)

theorem span_subset {P Q : Set (ℝ × ℝ)} (hQ : boxed Q) (h : P ⊆ Q) :
    spanLength z c P t ≤ spanLength z c Q t :=
  spanLength_le z c t (spanLength_nn z c t hQ)
    (fun u v hu hv => spanLength_ge z c t hQ u v (h hu) (h hv))

private theorem perturb (W : Set ℝ) (ho : IsOpen W) (hz : 0 ∈ W)
    (m : ℝ) (hm : m ≠ 0) : ∃ d ∈ W, d * m < 0 := by
  obtain ⟨l,r,⟨hl,hr⟩,hs⟩ := mem_nhds_iff_exists_Ioo_subset.mp (ho.mem_nhds hz)
  rcases lt_or_gt_of_ne hm with hn|hp
  · obtain ⟨d,hd,hr'⟩ := exists_between hr
    exact ⟨d,hs ⟨hl.trans hd,hr'⟩,mul_neg_of_pos_of_neg hd hn⟩
  · obtain ⟨d,hl',hd⟩ := exists_between hl
    exact ⟨d,hs ⟨hl',hd.trans hr⟩,mul_neg_of_neg_of_pos hd hp⟩

variable (P : Set (ℝ × ℝ)) (hbox : boxed P) (hopen : IsOpen P)
    (f : AffineKey) (a : ℝ)
    (hne : evalKey f (rayAt z c t 1) ≠ evalKey f (rayAt z c t 0))

include hbox hopen hne

theorem tie_span :
    spanLength z c (P ∩ {w | evalKey f w ≤ a}) t =
    spanLength z c (P ∩ {w | evalKey f w < a}) t := by
  have hb : boxed (P ∩ {w | evalKey f w < a}) := fun w hw => hbox w hw.1
  refine le_antisymm (spanLength_le z c t (spanLength_nn z c t hb) ?_)
    (span_subset z c t (fun w hw => hbox w hw.1)
      (fun w hw => ⟨hw.1,(show evalKey f w < a from hw.2).le⟩))
  intro u v hu hv
  let S (s : ℝ) := (fun d => rayAt z c t (s+d)) ⁻¹' P
  have ho (s : ℝ) : IsOpen (S s) := by
    apply hopen.preimage
    unfold rayAt
    fun_prop
  have hz : 0 ∈ S u ∩ S v := by
    simpa only [S,Set.mem_inter_iff,Set.mem_preimage,add_zero] using And.intro hu.1 hv.1
  let m := evalKey f (rayAt z c t 1) - evalKey f (rayAt z c t 0)
  obtain ⟨d,hd,hneg⟩ := perturb _ ((ho u).inter (ho v)) hz m (sub_ne_zero.mpr hne)
  have drop (s : ℝ) : evalKey f (rayAt z c t (s+d)) < evalKey f (rayAt z c t s) := by
    rw [← sub_neg]
    have h : evalKey f (rayAt z c t (s+d)) - evalKey f (rayAt z c t s) = d * m := by
      simp only [m,evalKey,rayAt]
      ring
    exact h.trans_lt hneg
  have h := spanLength_ge z c t hb (u+d) (v+d)
    ⟨hd.1,(drop u).trans_le hu.2⟩ ⟨hd.2,(drop v).trans_le hv.2⟩
  simpa only [add_sub_add_right_eq_sub] using h

theorem tie_between (V : Set (ℝ × ℝ)) (lo : P ∩ {w | evalKey f w < a} ⊆ V)
    (hi : V ⊆ P ∩ {w | evalKey f w ≤ a}) :
    spanLength z c V t = spanLength z c (P ∩ {w | evalKey f w ≤ a}) t := by
  refine le_antisymm (span_subset z c t (fun w hw => hbox w hw.1) hi) ?_
  rw [tie_span z c t P hbox hopen f a hne]
  exact span_subset z c t (fun w hw => hbox w (hi hw).1) lo

end NTL157.Mirror

#print axioms NTL157.Mirror.span_subset
#print axioms NTL157.Mirror.tie_span
#print axioms NTL157.Mirror.tie_between
