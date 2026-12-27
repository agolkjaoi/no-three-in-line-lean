import NTL157.AnglePlan

/-! Construct global clock values from disjoint pieces. The fallback
values play no role on any covered interior point, and no inhabited
index type is needed. A wall family can use any finite index type. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Knot
open Tune Angle NoThreeLine GridLine.Design
open scoped Classical

variable {u : ℕ}

private def selectPiece {T : Type} (v : Pieces u) (z : ℝ × ℝ) (f : Fin u → T) (base : T) :=
  if e : ∃ i, estate v i z then f (Classical.choose e) else base

private theorem select_eq {T : Type} (v : Pieces u)
    (hu : ∀ z, interior z → ∀ i j, estate v i z → estate v j z → i = j)
    (z : ℝ × ℝ) (hz : interior z) (i : Fin u) (hi : estate v i z)
    (f : Fin u → T) (base : T) : selectPiece v z f base = f i := by
  have e : ∃ j, estate v j z := ⟨i,hi⟩
  rw [selectPiece,dif_pos e]
  exact congrArg f (hu z hz _ i (Classical.choose_spec e) hi)

def makePlan (v : Pieces u)
    (hu : ∀ z, interior z → ∀ i j, estate v i z → estate v j z → i = j)
    (hc : ∀ z, interior z → ∀ i, estate v i z → inCell (v.cell i) z.1 z.2) :
    Plan u where
  v := v
  phase z := selectPiece v z (fun i => evalKey (v.phase i) z) 0
  value z := selectPiece v z (fun i => evalKey (v.value i) z) 0
  role z := selectPiece v z v.role 0
  unique := hu
  roles z hz i hi := select_eq v hu z hz i hi v.role 0
  cells := hc
  stages z hz i hi := (select_eq v hu z hz i hi (fun j => evalKey (v.phase j) z) 0).symm
  times z hz i hi := (select_eq v hu z hz i hi (fun j => evalKey (v.value j) z) 0).symm

theorem makePlan_v (v : Pieces u)
    (hu : ∀ z, interior z → ∀ i j, estate v i z → estate v j z → i = j)
    (hc : ∀ z, interior z → ∀ i, estate v i z → inCell (v.cell i) z.1 z.2) :
    (makePlan v hu hc).v = v := rfl

theorem wall_cover {A : Type} [Fintype A] (P : Plan u) (a : Density) (ds : A → Wall)
    (h : ∀ z, interior z → ∀ i, inCell i z.1 z.2 → 0 < a.g i →
      (∃ j, estate P.v j z) ∨ ∃ k, (ds k).X*z.1 + (ds k).Y*z.2 = (ds k).Z) :
    ∃ d : Fin (Fintype.card A) → Wall, P.full a d := by
  let e := Fintype.equivFin A
  refine ⟨fun j => ds (e.symm j),?_⟩
  intro z hz i hi hp
  rcases h z hz i hi hp with he|⟨k,hk⟩
  · exact Or.inl he
  · exact Or.inr ⟨e k,by simpa only [Equiv.symm_apply_apply] using hk⟩

end NTL157.Knot

#print axioms NTL157.Knot.makePlan_v
#print axioms NTL157.Knot.wall_cover
