import NTL157.ProxyShared
import NTL157.AtlasRawCross
import NTL157.AtlasRawForm
import NTL157.PartnerScale

/-! All locations, masses and residue conditions for a surviving
common-prime group come from the grid and the automatic exclusions. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine.Design.Labels
open Finset NoThreeLine
open scoped Classical

variable {n M P : ℕ} [Fact M.Prime] [NeZero P] {E : Type} [Fintype E]
    {a : Design n (2001*M*P) M E} (l : Labels a)
    {x : Grid n} {k : Code} {role : Fin a.q → Table.Role}

open Partner
variable {j : Tag a.q}

def multiplier {q : ℕ} (t : Tag q) : ℤ := t.2.1 * t.1 * ((t.1:ℤ) - t.2.1)

include l in
theorem actual_box (h : a.Parameters role) (hU : 2 ≤ a.U) (hM : n^12 ≤ M)
    (hj : j ∈ a.groups x) (he : a.layout.p j.2.2.1 = a.layout.p j.2.2.2)
    (hw : M ≤ a.layout.p j.2.2.1 ^ 2 * a.layout.k j.2.2.1)
    (hε : 2049 ≤ a.U^12*accuracy^2)
    (hp : 1 ≤ a.layout.p j.2.2.1*accuracy^2) {S : ℕ} (hs : 0 < S) :
    letI := a.prime j.2.2.1
    Box (a.box x (a.keep x) j) (a.boxMass x j) (a.layout.p j.2.2.1) (2001*M)
      (j.1*(2001*a.layout.p j.2.2.1*a.layout.k j.2.2.1)) S (n/j.1)
      (multiplier j) (Exceptional.unit n) accuracy := by
  letI := a.prime j.2.2.1
  have hv (W) (hw' : W ∈ a.box x (a.keep x) j) :
      residue (a.layout.p j.2.2.1) W ≠ 0 ∧ ¬ (a.layout.p j.2.2.1:ℤ) ∣ multiplier j := by
    obtain ⟨hk,ht⟩ := a.mem_box.mp hw'
    have hy := congrArg (fun i : Tag a.q => i.2.2.1) ht
    have hz := congrArg (fun i : Tag a.q => i.2.2.2) ht
    exact coeff_valid (l.kept_same hy hz h hU hM hk he hw)
  have sub : a.keep x ⊆ a.codes x := fun _ hc => (a.kept hc).1
  obtain ⟨c,hc,rfl⟩ := mem_image.mp hj
  have hW : c.2.2 ∈ a.box x (a.keep x) (a.tag x c) :=
    a.mem_box.mpr ⟨hc,rfl⟩
  have hwh := a.box_bounds sub hW
  have hb := (a.valid_code (sub hc)).1.1
  have hl := fun W (hW' : W ∈ a.box x (a.keep x) (a.tag x c)) => Exceptional.in_box _ W
    (a.valid_code (sub (a.mem_box.mp hW').1)).2.2
  have hm (W) (_ : W ∈ a.box x (a.keep x) (a.tag x c)) :
      0 ≤ a.boxMass x (a.tag x c) W ∧ a.boxMass x (a.tag x c) W ≤ Exceptional.unit n :=
    ⟨mul_nonneg (a.site _).nonneg (a.site _).nonneg, a.unit_bound h _ _⟩
  have ht := box_from_profile a h (a.tag x c).2.2.1 hb (lt_of_lt_of_le hwh.1 hwh.2.1)
    (by linarith only [hU]) hε hs _ _ hl (fun W hW' => (hv W hW').1)
    (by unfold Exceptional.unit; positivity) hm (hv _ hW).2
    (by unfold accuracy; positivity) hp
  rw [l.base] at ht
  exact ht

end NTL157.GridLine.Design.Labels

#print axioms NTL157.GridLine.Design.Labels.actual_box
