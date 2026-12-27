import NTL157.Atlas
import NTL157.ShiftBatch

/-! # D5. Signed coefficient tiles

A piece has one displacement vector and one sign. Its positive
coefficient pairs map to actual codes by taking the first coordinate
as denominator and restoring the sign of the second. Injectivity within
one tile follows from the domain condition.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.Shift
open GridLine Finset
open scoped Classical

namespace Piece

def signedCode (p : Piece) (W : Dir) (i : Index) : Code :=
  (i.1.natAbs,if p.neg then -i.2 else i.2,W)

variable (p : Piece) {d : Rule} {η : ℝ}

theorem positive (h : p.Fits d η) {i : Index} (hi : i ∈ p.s) :
    0 < i.1 ∧ 0 < i.2 ∧ i.2 ≤ i.1 := by
  obtain ⟨l,_,a,_,hl,ha,hs⟩ := h.domain.box
  have hi' := ((hs i).mp hi).1
  have := h.lower
  unfold inside at hi'
  omega

theorem signed_inj (W : Dir) (h : p.Fits d η) :
    Set.InjOn (p.signedCode W) ↑p.s := by
  intro i hi j hj he
  have hu := p.positive h hi
  have hv := p.positive h hj
  have hz := congrArg Prod.fst he
  have hk := congrArg (fun k : Code => k.2.1) he
  simp only [signedCode] at hz hk
  exact Prod.ext (by omega) (by split at hk <;> omega)

end Piece

namespace Batch
variable (s : Batch) (W : Fin s.k → Dir)

def tile (j : Fin s.k) := (s.piece j).s.image ((s.piece j).signedCode (W j))

def tiles := univ.biUnion (s.tile W)

def padding := ∑ j, (s.piece j).weight * (s.η * ((s.piece j).N:ℝ)^2)

theorem mem_tiles {k : Code} :
    k ∈ s.tiles W ↔ ∃ j i, i ∈ (s.piece j).s ∧ (s.piece j).signedCode (W j) i = k := by
  simp only [tiles,mem_biUnion,mem_univ,true_and,tile,mem_image]

theorem sum_tile {M V : ℕ} (h : s.Checks M V) (j : Fin s.k) (f : Code → ℝ) :
    (∑ c ∈ s.tile W j, f c) =
      ∑ i ∈ (s.piece j).s, f ((s.piece j).signedCode (W j) i) :=
  sum_image ((s.piece j).signed_inj (W j) (h.fits j))

theorem padding_nn {M V : ℕ} (h : s.Checks M V) : 0 ≤ s.padding :=
  sum_nonneg fun j _ =>
    mul_nonneg (h.fits j).pos (mul_nonneg h.error.le (sq_nonneg _))

end Batch
end NTL157.Shift

#print axioms NTL157.Shift.Piece.positive
#print axioms NTL157.Shift.Piece.signed_inj
#print axioms NTL157.Shift.Batch.mem_tiles
#print axioms NTL157.Shift.Batch.sum_tile
#print axioms NTL157.Shift.Batch.padding_nn
