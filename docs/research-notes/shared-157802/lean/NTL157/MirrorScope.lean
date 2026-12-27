import NTL157.MirrorRoot
import NTL157.MirrorFixed

/-! A representative in the lower half has a positive source triangle
of the orientation enumerated by the verifier. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Mirror
open Tune NoThreeLine GridLine Finset
open scoped Classical

open Angle Knot GridLine.Design

def InHalf (i : Grid 160) (s : Bool) : Prop :=
  0 < actual.g i ∧ (i.2.val < i.1.val ∨ (i.2.val = i.1.val ∧ s = false))

theorem orient (i : Grid 160) (s : Bool) (z : ℝ × ℝ) (ht : holds (triFaces i s) z)
    (hg : 0 < actual.g i) (hz : z.2 < z.1) : InHalf i s := by
  obtain ⟨_,hx,hy,_,hd⟩ := (tri_spec i s z).mp ht
  refine ⟨hg,?_⟩
  have he : (i.2.val:ℝ) < i.1.val + 1 := by linarith only [hy,hx,hz]
  have hj : i.2.val < i.1.val+1 := by exact_mod_cast he
  rcases (Nat.le_of_lt_succ hj).lt_or_eq with h|h
  · exact Or.inl h
  · refine Or.inr ⟨h,?_⟩
    cases s with
    | false => rfl
    | true =>
      simp only [if_true,h] at hd
      linarith only [hd,hz]

theorem root_cover (z : ℝ × ℝ) (hz : interior z) (hr : ∃ r, estate fixed.v r z)
    (hy : z.2 < z.1) :
    ∃ i s j, InHalf i s ∧ (baseShape i s).has z ∧
      window j (evalKey (fieldKey fields.T i s) z) ∧ fixed.role z = classOf i s j := by
  obtain ⟨r,hr⟩ := hr
  obtain ⟨hg,ht,hw⟩ := (estate_spec r z).mp hr
  exact ⟨_,_,_,orient _ _ _ ht hg hy,base_has _ _ _ ht,hw,fixed.roles z hz r hr⟩

end NTL157.Mirror

#print axioms NTL157.Mirror.orient
#print axioms NTL157.Mirror.root_cover
