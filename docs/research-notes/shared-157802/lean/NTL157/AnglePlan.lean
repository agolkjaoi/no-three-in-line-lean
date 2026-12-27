import NTL157.AnglePoly

/-! A single description of a schedule on the normalized square.
All of its data are independent of the grid size. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Angle
open NoThreeLine GridLine Finset
open scoped Classical

open Tune GridLine.Design

variable {u n w : ℕ}

def mid (x : Grid n) := (centre x.1, centre x.2)

def evalKey (f : AffineKey) (z : ℝ × ℝ) : ℝ := f.X*z.1 + f.Y*z.2 + f.Z

def liftKey (n : ℕ) (f : AffineKey) : AffineKey :=
  ⟨f.X/n, f.Y/n, f.Z+(f.X+f.Y)/(2*n)⟩

def liftFace (n : ℕ) (f : Face) : Face := ⟨liftKey n f.key, f.bound, f.strict⟩

def liftPieces (n : ℕ) (v : Pieces u) : Pieces u where
  sides i := (v.sides i).map (liftFace n)
  phase i := liftKey n (v.phase i)
  value i := liftKey n (v.value i)
  role := v.role
  cell := v.cell

def estate (v : Pieces u) (i : Fin u) (z : ℝ × ℝ) :=
  ∀ f ∈ v.sides i, evalKey f.key z < f.bound ∨
    (evalKey f.key z = f.bound ∧ f.strict = false)

def interior (z : ℝ × ℝ) : Prop := 0 < z.1 ∧ z.1 < 1 ∧ 0 < z.2 ∧ z.2 < 1

structure Plan (u : ℕ) where
  v : Pieces u
  phase : ℝ × ℝ → ℝ
  value : ℝ × ℝ → ℝ
  role : ℝ × ℝ → Table.Role
  unique : ∀ z, interior z → ∀ i j, estate v i z → estate v j z → i = j
  roles : ∀ z, interior z → ∀ i, estate v i z → role z = v.role i
  cells : ∀ z, interior z → ∀ i, estate v i z → inCell (v.cell i) z.1 z.2
  stages : ∀ z, interior z → ∀ i, estate v i z → evalKey (v.phase i) z = phase z
  times : ∀ z, interior z → ∀ i, estate v i z → evalKey (v.value i) z = value z

def Plan.picture (P : Plan u) (n : ℕ) : Picture n where
  sites := univ.filter fun x => ∃ i, estate P.v i (mid x)
  phase x := P.phase (mid x)
  value x := P.value (mid x)
  role x := P.role (mid x)

def Plan.full (P : Plan u) (a : Density) (d : Fin w → Wall) : Prop :=
  ∀ z, interior z → ∀ i, inCell i z.1 z.2 → 0 < a.g i →
    (∃ j, estate P.v j z) ∨ ∃ k, (d k).X*z.1 + (d k).Y*z.2 = (d k).Z

theorem lift_eval (hn : 0 < n) (f : AffineKey) (z : ℝ × ℝ) :
    extendKey n (liftKey n f) z = evalKey f z := by
  have hp : 0 < (n:ℝ) := by exact_mod_cast hn
  unfold extendKey liftKey evalKey
  dsimp
  field_simp
  ring

theorem mid_interior (x : Grid n) : interior (mid x) := by
  have e (k : Fin n) : 0 < centre k ∧ centre k < 1 := by
    have hn : 0 < (n:ℝ) := Nat.cast_pos.mpr (Nat.zero_lt_of_lt k.isLt)
    have he : (k.val:ℝ) + 1 ≤ n := by exact_mod_cast (show k.val+1 ≤ n from k.isLt)
    unfold centre
    exact ⟨by positivity, (div_lt_iff₀ hn).mpr (by linarith only [he])⟩
  exact ⟨(e x.1).1,(e x.1).2,e x.2⟩

theorem lift_faces (hn : 0 < n) (v : Pieces u) (i : Fin u) (z : ℝ × ℝ) :
    (∀ f ∈ (liftPieces n v).sides i, cutFace n f z) ↔ estate v i z := by
  simp only [liftPieces,List.forall_mem_map,cutFace,liftFace,lift_eval hn,estate]

end NTL157.Angle

#print axioms NTL157.Angle.lift_eval
#print axioms NTL157.Angle.mid_interior
#print axioms NTL157.Angle.lift_faces
