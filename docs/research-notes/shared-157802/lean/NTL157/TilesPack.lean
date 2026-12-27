import NTL157.Tiling
import NTL157.Padding

/-! # D5. Package arbitrary finite tile and rule index sets

A family of geometric pieces can use its natural indexing type. Renumbering
it as a shift batch preserves the code set, the matching data, and the
number of rules. For sparsity only an auxiliary index distinguishing
pieces at a fixed displacement is needed.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.Shift
open Finset GridLine NoThreeLine
open scoped Classical

structure Pack (ι τ : Type) where
  piece : ι → Piece
  W : ι → Dir
  key : ι → τ
  rule : τ → Rule
  η : ℝ
  T : ℝ

namespace Pack
variable {ι τ : Type} (p : Pack ι τ)

def part (i : ι) := (p.piece i).s.image ((p.piece i).signedCode (p.W i))

variable [Fintype ι] [Fintype τ]

def batch : Batch where
  m := Fintype.card τ
  k := Fintype.card ι
  rule j := p.rule ((Fintype.equivFin τ).symm j)
  piece j := p.piece ((Fintype.equivFin ι).symm j)
  key j := Fintype.equivFin τ (p.key ((Fintype.equivFin ι).symm j))
  η := p.η
  T := p.T

def vec (j : Fin p.batch.k) := p.W ((Fintype.equivFin ι).symm j)

theorem rule_key (j : Fin p.batch.k) :
    p.batch.rule (p.batch.key j) = p.rule (p.key ((Fintype.equivFin ι).symm j)) := by
  simp only [batch, Equiv.symm_apply_apply]

theorem checks {M V : ℕ} (hη : 0 < p.η) (hsmall : p.η ≤ 1) (hT : 0 < p.T)
    (hvalid : ∀ r, (p.rule r).Check M V p.T)
    (hfits : ∀ i, (p.piece i).Fits (p.rule (p.key i)) p.η) :
    p.batch.Checks M V := by
  refine ⟨hη,hsmall,hT,fun j => hvalid ((Fintype.equivFin τ).symm j),?_⟩
  intro j
  rw [p.rule_key]
  exact hfits _

theorem allowance : p.batch.allowance = (Fintype.card τ:ℝ)*(15/p.T) := rfl

theorem tile (j : Fin p.batch.k) :
    p.batch.tile p.vec j = p.part ((Fintype.equivFin ι).symm j) := rfl

theorem mem_tiles {c : Code} : c ∈ p.batch.tiles p.vec ↔ ∃ i, c ∈ p.part i := by
  rw [Batch.tiles, mem_biUnion]
  constructor
  · rintro ⟨j,_,hc⟩
    exact ⟨(Fintype.equivFin ι).symm j,hc⟩
  · rintro ⟨i,hi⟩
    refine ⟨Fintype.equivFin ι i,mem_univ _,?_⟩
    rw [p.tile,Equiv.symm_apply_apply]
    exact hi

theorem cover {c : Code} {i : ι} (hc : c ∈ p.part i) : c ∈ p.batch.tiles p.vec :=
  p.mem_tiles.mpr ⟨i,hc⟩

theorem tiling {n M P : ℕ} [Fact M.Prime] {E : Type}
    {a : Design n (2001*M*P) M E} {l : a.Labels} {x : Grid n}
    (hactual : ∀ i, p.part i ⊆ a.codes x)
    (hdis : ∀ i j c, c ∈ p.part i → c ∈ p.part j → i = j)
    (hmatch : ∀ i c, c ∈ p.part i → l.Matches x (p.piece i) (p.rule (p.key i)) c) :
    l.Tiling x p.batch p.vec := by
  refine ⟨?_,?_,?_⟩
  · intro c hc
    obtain ⟨i,hi⟩ := p.mem_tiles.mp hc
    exact hactual i hi
  · intro i _ j _ hne
    refine disjoint_left.mpr fun c hi hj => hne ?_
    exact (Fintype.equivFin ι).symm.injective
      (hdis ((Fintype.equivFin ι).symm i) ((Fintype.equivFin ι).symm j) c hi hj)
  · intro j c hc
    rw [p.rule_key]
    exact hmatch ((Fintype.equivFin ι).symm j) c hc

theorem sparse {n : ℕ} {κ : Type} [Fintype κ] (idx : ι → κ)
    (hinj : ∀ i j, p.W i = p.W j → idx i = idx j → i = j)
    (hvectors : ∀ i, p.W i ≠ 0 ∧ ht (p.W i) ≤ n)
    (hlength : ∀ i, (p.piece i).N ≤ 2*(n / ht (p.W i)))
    (hnonneg : 0 ≤ p.η) (hweight : ∀ i, (p.piece i).weight ≤ Exceptional.unit n)
    (herror : p.η * Fintype.card κ ≤ 1/10^16) :
    p.batch.Sparse n p.vec (Fintype.card κ) := by
  let e := (Fintype.equivFin ι).symm
  refine ⟨fun j => hvectors (e j),fun j => hlength (e j),hnonneg,
    fun j => hweight (e j),?_,herror⟩
  intro w
  rw [← card_univ]
  apply card_le_card_of_injOn (fun j => idx (e j))
  · exact fun _ _ => mem_univ _
  · intro i hi j hj he
    exact e.injective (hinj (e i) (e j)
      ((mem_filter.mp hi).2.trans (mem_filter.mp hj).2.symm) he)

end Pack
end NTL157.Shift

#print axioms NTL157.Shift.Pack.rule_key
#print axioms NTL157.Shift.Pack.checks
#print axioms NTL157.Shift.Pack.allowance
#print axioms NTL157.Shift.Pack.tile
#print axioms NTL157.Shift.Pack.mem_tiles
#print axioms NTL157.Shift.Pack.cover
#print axioms NTL157.Shift.Pack.tiling
#print axioms NTL157.Shift.Pack.sparse
