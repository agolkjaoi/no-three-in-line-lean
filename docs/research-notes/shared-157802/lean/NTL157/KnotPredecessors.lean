import NTL157.KnotActual
import NTL157.KnotAligned
import NTL157.KnotBandOrder

/-! A common affine threshold contains all preceding sites at a late
pivot. This includes the earlier phase, with no tie convention needed
on the outer envelope. The early case uses the restricted U field. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Knot
open Tune NoThreeLine GridLine Finset
open scoped Classical

open Angle

variable (a : Density) (F : Fields) (i : Grid 160) (s : Bool)
    (j : Fin 4) (z : ℝ × ℝ)

def largeZone (v : ℝ) : Set (ℝ × ℝ) :=
  {w | w.1 ∈ Set.Icc (0:ℝ) 1 ∧ w.2 ∈ Set.Icc (0:ℝ) 1 ∧
    holds (triFaces i s) w ∧ evalKey (fieldKey F.S i s) w ≤ v}

def smallZone (v : ℝ) : Set (ℝ × ℝ) :=
  {w | w.1 ∈ Set.Icc (0:ℝ) 1 ∧ w.2 ∈ Set.Icc (0:ℝ) 1 ∧
    holds (triFaces i s) w ∧ evalKey (fieldKey F.T i s) w < cut 0 ∧
    evalKey (fieldKey F.U i s) w ≤ v}

def sectionOf := (schedule a F).zone z (orderPieces (i,s,j))

theorem in_section (w : ℝ × ℝ) (h : w ∈ sectionOf a F i s j z) :
    holds (triFaces i s) w ∧ bh (bandFaces (fieldKey F.T i s) j) w ∧
    (evalKey (phaseKey j) w < (schedule a F).phase z ∨
      (evalKey (phaseKey j) w = (schedule a F).phase z ∧
       evalKey (clockKey F i s j) w ≤ (schedule a F).value z)) := by
  have hp := (in_piece a F _ w).mp h.2.2.1
  simp only [Equiv.symm_apply_apply] at hp
  refine ⟨hp.2.1,hp.2.2,?_⟩
  have he := h.2.2.2
  have e₁ : (schedule a F).v.phase (orderPieces (i,s,j)) = phaseKey j := by
    simp only [schedule,makePlan_v,pieces,Equiv.symm_apply_apply]
  have e₂ : (schedule a F).v.value (orderPieces (i,s,j)) = clockKey F i s j := by
    simp only [schedule,makePlan_v,pieces,Equiv.symm_apply_apply]
  rw [e₁,e₂] at he
  exact he.imp_right fun p => ⟨p.1,p.2.elim le_of_lt fun k => k.1.le⟩

theorem large_contains (hf : Aligned F) (ha : (schedule a F).phase z = 1)
    (hv : cut 0 ≤ (schedule a F).value z) :
    sectionOf a F i s j z ⊆ largeZone F i s ((schedule a F).value z) := by
  intro w h
  obtain ⟨ht,hb,he⟩ := in_section a F i s j z w h
  exact ⟨h.1,h.2.1,ht,late_precedes F i s j w _ _ hb (hf i s w ht) ha hv he⟩

theorem small_contains (ha : (schedule a F).phase z = 0) :
    sectionOf a F i s j z ⊆ smallZone F i s ((schedule a F).value z) := by
  intro w h
  obtain ⟨ht,hb,he⟩ := in_section a F i s j z w h
  have hh := early_precedes F i s j w _ _ hb ha he
  exact ⟨h.1,h.2.1,ht,(band_early _ _ _ hb).mp hh.1,hh.2⟩

theorem separate (k : Fin 4) (hne : j ≠ k)
    (w : ℝ × ℝ) (h : w ∈ sectionOf a F i s j z)
    (h' : w ∈ sectionOf a F i s k z) : False :=
  hne (band_unique _ _ _ _ (in_section a F i s j z w h).2.1 (in_section a F i s k z w h').2.1)

end NTL157.Knot

#print axioms NTL157.Knot.in_section
#print axioms NTL157.Knot.large_contains
#print axioms NTL157.Knot.small_contains
#print axioms NTL157.Knot.separate
