import NTL157.MirrorGeometry
import NTL157.MirrorRay

/-! A predecessor region with an arbitrary decision on time ties.
At a transverse direction that decision does not affect the span. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Mirror
open Tune NoThreeLine GridLine Finset
open scoped Classical

open Angle Knot GridLine.Design

variable {u : ℕ} {P : Plan u} {a : Density} (R : Reflects P a)
    (z : ℝ × ℝ) (i : Fin u)

def tied (P : Plan u) (z : ℝ × ℝ) (i : Fin u) (L : ℝ × ℝ → Prop) : Set (ℝ × ℝ) :=
  {w | estate P.v i w ∧
    (evalKey (P.v.phase i) w < P.phase z ∨
      (evalKey (P.v.phase i) w = P.phase z ∧
        (evalKey (P.v.value i) w < P.value z ∨
          (evalKey (P.v.value i) w = P.value z ∧ L w))))}

def earlier (z w : ℝ × ℝ) := w.1 < z.1 ∨ w.1 = z.1 ∧ w.2 < z.2

include R

theorem tie_order : P.zone z i = tied P z i (earlier z) := by
  ext w
  constructor
  · intro hw
    exact hw.2.2
  · intro hw
    have hb := closed_coords (R.inside i w hw.1)
    exact ⟨hb.1,hb.2,hw⟩

theorem tie_pull (hz : interior z) (hr : ∃ r, estate P.v r z) :
    pull (P.zone z.swap (R.perm i)) = tied P z i (fun w => earlier z.swap w.swap) := by
  obtain ⟨_,_,hp,hv⟩ := at_mirror R z hz hr
  rw [tie_order R]
  ext w
  simp only [pull,tied,Set.mem_setOf_eq,R.sites,R.stages,R.times,hp,hv]

theorem tie_irrel (c : Chart) (t : ℝ)
    (hne : evalKey (P.v.value i) (rayAt z c t 1) ≠ evalKey (P.v.value i) (rayAt z c t 0))
    (L M : ℝ × ℝ → Prop) :
    spanLength z c (tied P z i L) t = spanLength z c (tied P z i M) t := by
  by_cases hs : evalKey (P.v.phase i) (0,0) = P.phase z
  · have h (K : ℝ × ℝ → Prop) : spanLength z c (tied P z i K) t =
        spanLength z c ({w | estate P.v i w} ∩
          {w | evalKey (P.v.value i) w ≤ P.value z}) t := by
      refine tie_between z c t _ (fun w hw => closed_coords (R.inside i w hw))
        (R.openSet i) (P.v.value i) (P.value z) hne _ ?_ ?_
      · intro w hw
        exact ⟨hw.1,Or.inr ⟨(R.constant i w).trans hs,Or.inl hw.2⟩⟩
      · intro w hw
        refine ⟨hw.1,?_⟩
        rcases hw.2 with hlt|⟨_,h'|⟨h',_⟩⟩
        · exact (hlt.ne ((R.constant i w).trans hs)).elim
        · exact h'.le
        · exact h'.le
    exact (h L).trans (h M).symm
  · have he : tied P z i L = tied P z i M := by
      ext w
      have hn : evalKey (P.v.phase i) w ≠ P.phase z := by rw [R.constant i w]; exact hs
      simp only [tied,Set.mem_setOf_eq,hn,false_and,or_false]
    rw [he]

theorem span_mirror (hz : interior z) (hr : ∃ r, estate P.v r z) (c : Chart) (t : ℝ)
    (hne : evalKey (P.v.value i) (rayAt z c t 1) ≠ evalKey (P.v.value i) (rayAt z c t 0)) :
    spanLength z c (P.zone z i) t =
      spanLength z.swap (flipChart c) (P.zone z.swap (R.perm i)) t := by
  rw [← pull_span,tie_pull R z i hz hr,tie_order R]
  exact tie_irrel R z i c t hne _ _

end NTL157.Mirror

#print axioms NTL157.Mirror.tie_order
#print axioms NTL157.Mirror.tie_pull
#print axioms NTL157.Mirror.tie_irrel
#print axioms NTL157.Mirror.span_mirror
