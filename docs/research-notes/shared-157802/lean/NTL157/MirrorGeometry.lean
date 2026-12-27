import NTL157.KnotActual
import NTL157.MirrorTie

/-! Transposition preserves the first two keys and relabels the pieces.
We keep the original coordinate tie break on both sides. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Mirror
open Tune NoThreeLine GridLine Finset
open scoped Classical

open Angle Knot GridLine.Design

variable {u : ℕ}

structure Reflects (P : Plan u) (a : Density) where
  perm : Fin u ≃ Fin u
  sites : ∀ i z, estate P.v (perm i) (Prod.swap z) ↔ estate P.v i z
  labels : ∀ i, P.v.role (perm i) = P.v.role i
  weights : ∀ i, a.g (P.v.cell (perm i)) = a.g (P.v.cell i)
  stages : ∀ i z, evalKey (P.v.phase (perm i)) (Prod.swap z) = evalKey (P.v.phase i) z
  times : ∀ i z, evalKey (P.v.value (perm i)) (Prod.swap z) = evalKey (P.v.value i) z
  constant : ∀ i w, evalKey (P.v.phase i) w = evalKey (P.v.phase i) (0,0)
  active : ∀ i, (P.v.value i).X ≠ 0 ∨ (P.v.value i).Y ≠ 0
  openSet : ∀ i, IsOpen {w | estate P.v i w}
  inside : ∀ i w, estate P.v i w → interior w

theorem swap_interior {z : ℝ × ℝ} (h : interior z) : interior z.swap :=
  ⟨h.2.2.1,h.2.2.2,h.1,h.2.1⟩

theorem closed_coords {z : ℝ × ℝ} (h : interior z) :
    z.1 ∈ Set.Icc (0:ℝ) 1 ∧ z.2 ∈ Set.Icc (0:ℝ) 1 :=
  ⟨⟨h.1.le,h.2.1.le⟩,h.2.2.1.le,h.2.2.2.le⟩

variable {P : Plan u} {a : Density} (R : Reflects P a) (z : ℝ × ℝ)
include R

theorem at_mirror (hz : interior z) (hr : ∃ i, estate P.v i z) :
    (∃ i, estate P.v i z.swap) ∧ P.role z.swap = P.role z ∧
    P.phase z.swap = P.phase z ∧ P.value z.swap = P.value z := by
  obtain ⟨i,hi⟩ := hr
  have h := (R.sites i z).mpr hi
  have ht := swap_interior hz
  refine ⟨⟨_,h⟩,?_,?_,?_⟩
  · rw [P.roles _ ht _ h,P.roles _ hz i hi,R.labels]
  · rw [← P.stages _ ht _ h,← P.stages _ hz i hi,R.stages]
  · rw [← P.times _ ht _ h,← P.times _ hz i hi,R.times]

end NTL157.Mirror

#print axioms NTL157.Mirror.swap_interior
#print axioms NTL157.Mirror.closed_coords
#print axioms NTL157.Mirror.at_mirror
