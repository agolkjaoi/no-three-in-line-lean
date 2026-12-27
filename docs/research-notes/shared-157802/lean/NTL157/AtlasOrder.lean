import NTL157.AtlasUnique
import NTL157.Pairs

/-! Replacing the double cover with an oriented summation is an exact
identity for every weight function, including signed weights. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine
open Finset NoThreeLine Plane
open scoped Classical

variable {n : ℕ} {x y z : Grid n} {d : Dir}

def oriented (x : Grid n) (d : Dir) (S : Finset (Grid n)) :=
  (S ×ˢ S).filter fun p => p.1 ≠ p.2 ∧ front x d p.1 p.2

theorem mem_oriented {S : Finset (Grid n)} :
    (y,z) ∈ oriented x d S ↔ y ∈ S ∧ z ∈ S ∧ y ≠ z ∧ front x d y z := by
  simp only [oriented,mem_filter,mem_product,and_assoc]

theorem risk_oriented {S : Finset (Grid n)} (h : S ⊆ line x d) (f : Grid n → ℝ) :
    Pairs.risk S f = ∑ p ∈ oriented x d S, f p.1 * f p.2 := by
  let g (y z : Grid n) := if y ≠ z ∧ front x d y z then f y*f z else 0
  have split (y) (hy : y ∈ S) (z) (hz : z ∈ S) :
      (if y = z then (0:ℝ) else f y*f z) = g y z + g z y := by
    by_cases he : y = z
    · simp [he,g]
    have iff := front_iff (h hy) (h hz) he
    by_cases hf : front x d y z
    · simp [g,he,Ne.symm he,hf,iff.mp hf]
    · have hr : front x d z y := by by_contra hh; exact hf (iff.mpr hh)
      simp [g,he,Ne.symm he,hf,hr,mul_comm]
  have hh : (∑ y ∈ S, ∑ z ∈ S, if y = z then (0:ℝ) else f y*f z) =
      ∑ y ∈ S, ∑ z ∈ S, (g y z + g z y) :=
    sum_congr rfl fun y hy => sum_congr rfl fun z hz => split y hy z hz
  rw [Pairs.risk,oriented,sum_filter,sum_product]
  convert (congrArg (fun t : ℝ => t/2) hh).trans ?_ using 1
  all_goals try exact congrArg (fun t : ℝ => t/2) (sum_congr rfl fun y _ =>
    sum_congr rfl fun z _ => by by_cases e : y = z <;> simp [e])
  simp only [sum_add_distrib]
  rw [sum_comm (f := fun y z => g z y)]
  change ((∑ y ∈ S, ∑ z ∈ S, g y z) + ∑ y ∈ S, ∑ z ∈ S, g y z) / 2 =
    ∑ y ∈ S, ∑ z ∈ S, g y z
  ring

def readPoint (x : Grid n) (W : Dir) (i : ℤ) : Grid n :=
  if h : ∃ y, step W x y i then h.choose else x

theorem readPoint_eq {W : Dir} {i : ℤ} (h : step W x y i) : readPoint x W i = y := by
  have he : ∃ v, step W x v i := ⟨y,h⟩
  rw [readPoint,dif_pos he]
  suffices ∀ v : Grid n, step W x v i → v = y from this _ he.choose_spec
  intro v hv
  unfold step at h hv
  exact Prod.ext (Fin.ext (by omega)) (Fin.ext (by omega))

def first (x : Grid n) (c : Code) := readPoint x c.2.2 c.2.1
def last (x : Grid n) (c : Code) := readPoint x c.2.2 c.1

theorem Encoded.read {c : Code} (h : Encoded x y z d c) :
    first x c = y ∧ last x c = z := ⟨readPoint_eq h.near,readPoint_eq h.far⟩

def code (x : Grid n) (d : Dir) (p : Grid n × Grid n) : Code :=
  if h : ∃ c, Encoded x p.1 p.2 d c then h.choose else (0,0,0)

theorem Encoded.key {c : Code} (h : Encoded x y z d c) : code x d (y,z) = c := by
  have he : ∃ c', Encoded x y z d c' := ⟨c,h⟩
  rw [code,dif_pos he]
  exact he.choose_spec.unique h

end NTL157.GridLine

#print axioms NTL157.GridLine.mem_oriented
#print axioms NTL157.GridLine.risk_oriented
#print axioms NTL157.GridLine.readPoint_eq
#print axioms NTL157.GridLine.Encoded.read
#print axioms NTL157.GridLine.Encoded.key
