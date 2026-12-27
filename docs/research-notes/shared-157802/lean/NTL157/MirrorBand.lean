import NTL157.MirrorGeometry

/-! An affine field with nonzero gradient gives open clock bands.
We record the test explicitly to transport it through transposition. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Mirror
open Tune NoThreeLine GridLine Finset
open scoped Classical

open Angle Knot GridLine.Design

def window (j : Fin 4) (t : ℝ) : Prop :=
  if j.val = 0 then t < cut 0 else
  if j.val = 1 then cut 0 < t ∧ t < cut 1 else
  if j.val = 2 then cut 1 < t ∧ t < cut 2 else cut 2 < t

private def lower (f : AffineKey) (j : Fin 3) : Face :=
  ⟨⟨-f.X,-f.Y,-f.Z⟩,-cut j,@ite Bool (f.X = 0 ∧ f.Y = 0) (Classical.propDecidable _) false true⟩

private def upper (f : AffineKey) (j : Fin 3) : Face := ⟨f,cut j,true⟩

theorem band_iff (f : AffineKey) (hf : f.X ≠ 0 ∨ f.Y ≠ 0) (j : Fin 4) (z : ℝ × ℝ) :
    bh (bandFaces f j) z ↔ window j (evalKey f z) := by
  have he : ¬(f.X = 0 ∧ f.Y = 0) := fun h => hf.elim (· h.1) (· h.2)
  have hi (k : Fin 3) : bh [upper f k] z ↔ evalKey f z < cut k := by
    simp [upper,bh]
  have lo (k : Fin 3) (l : List Face) :
      bh (lower f k :: l) z ↔ cut k < evalKey f z ∧ bh l z := by
    have eq : evalKey ⟨-f.X,-f.Y,-f.Z⟩ z = -evalKey f z := by simp [evalKey]; ring
    simp [bh,lower,he,eq]
  fin_cases j
  · exact hi 0
  · exact (lo 0 [upper f 1]).trans (and_congr_right fun _ => hi 1)
  · exact (lo 1 [upper f 2]).trans (and_congr_right fun _ => hi 2)
  · exact (lo 2 []).trans (show _ ↔ cut 2 < evalKey f z by simp [bh])

theorem window_open (j : Fin 4) (f : AffineKey) : IsOpen {z | window j (evalKey f z)} := by
  have hc : Continuous (evalKey f) := by unfold evalKey; fun_prop
  fin_cases j
  · exact isOpen_lt hc continuous_const
  · exact (isOpen_lt continuous_const hc).inter (isOpen_lt hc continuous_const)
  · exact (isOpen_lt continuous_const hc).inter (isOpen_lt hc continuous_const)
  · exact isOpen_lt continuous_const hc

end NTL157.Mirror

#print axioms NTL157.Mirror.band_iff
#print axioms NTL157.Mirror.window_open
