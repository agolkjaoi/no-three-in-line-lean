import NTL157.GridLine
import NTL157.LowLayout

/-! Signed offsets and exact line segments on the bounded board. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine
open Finset NoThreeLine
open scoped Classical

variable {n : ℕ} {x y z : Grid n} {d : Dir} {i j : ℤ}

def line (x : Grid n) (d : Dir) : Finset (Grid n) :=
  univ.filter fun y => ∃ j, step d x y j

def idx (x : Grid n) (d : Dir) (y : Grid n) : ℤ :=
  if h : ∃ j, step d x y j then h.choose else 0

theorem mem_line : y ∈ line x d ↔ ∃ j, step d x y j := by
  simp [line]

theorem self (x : Grid n) (d : Dir) : x ∈ line x d :=
  mem_line.mpr ⟨0, by simp [step]⟩

theorem spec (h : y ∈ line x d) : step d x y (idx x d y) := by
  have he := mem_line.mp h
  exact (show idx x d y = he.choose from dif_pos he).symm ▸ he.choose_spec

theorem step_sub (hy : step d x y i) (hz : step d x z j) :
    step d z y (i-j) := by
  unfold step at *
  constructor <;> rw [sub_mul] <;> omega

theorem line_eq (h : y ∈ line x d) : line y d = line x d := by
  have h' : x ∈ line y d := mem_line.mpr ⟨_,step_sub (spec (self x d)) (spec h)⟩
  ext z
  exact ⟨fun hz => mem_line.mpr ⟨_,step_sub (spec hz) (spec h')⟩,
    fun hz => mem_line.mpr ⟨_,step_sub (spec hz) (spec h)⟩⟩

theorem index_inj (x : Grid n) (d : Dir) : Set.InjOn (idx x d) ↑(line x d) := by
  intro y hy z hz he
  have hs := spec hy
  rw [he] at hs
  have ht := spec hz
  unfold step at hs ht
  exact Prod.ext (Fin.ext (by omega)) (Fin.ext (by omega))

theorem index_ne (hy : y ∈ line x d) (hx : y ≠ x) : 0 < (idx x d y).natAbs := by
  have hs := spec hy
  by_contra! h
  have he : idx x d y = 0 := by omega
  simp only [step, he, zero_mul] at hs
  exact hx (Prod.ext (Fin.ext (by omega)) (Fin.ext (by omega)))

theorem length (h : step d x y j) : j.natAbs * ht d < n := by
  have a := congrArg Int.natAbs h.1
  have b := congrArg Int.natAbs h.2
  rw [Int.natAbs_mul] at a b
  rcases le_total d.1.natAbs d.2.natAbs with he|he
  · rw [ht, max_eq_right he, ← b]; omega
  · rw [ht, max_eq_left he, ← a]; omega

theorem short (hd : good d) (hy : y ∈ line x d) :
    (idx x d y).natAbs ≤ n/ht d :=
  (Nat.le_div_iff_mul_le (ht_pos hd)).mpr (length (spec hy)).le

theorem displacement (M : ℕ) [Fact M.Prime] (h : step d x y j) :
    pos M y - pos M x = ((j:ZMod M)*(vec M d).1, (j:ZMod M)*(vec M d).2) := by
  have h1 := congrArg (fun a : ℤ => (a : ZMod M)) h.1
  have h2 := congrArg (fun a : ℤ => (a : ZMod M)) h.2
  simp only [Int.cast_sub, Int.cast_mul, Int.cast_natCast] at h1 h2
  exact Prod.ext h1 h2

def seg (p M : ℕ) [Fact p.Prime] [Fact M.Prime] (x : Grid n) (d : Dir) (hd : good d) :
    Four.Segment p M where
  D := vec M d
  v := vec p d
  I := (line x d).image (idx x d)
  N := n/ht d
  slope := vec_ne hd
  field := vec_ne hd
  short := by
    intro i hi
    obtain ⟨y,hy,rfl⟩ := mem_image.mp hi
    exact short hd hy
  span := by
    intro i hi j hj
    obtain ⟨y,hy,rfl⟩ := mem_image.mp hi
    obtain ⟨z,hz,rfl⟩ := mem_image.mp hj
    exact (Nat.le_div_iff_mul_le (ht_pos hd)).mpr (length (step_sub (spec hy) (spec hz))).le

theorem chart {M L : ℕ} [Fact M.Prime] {E : Type}
    (site : Grid n → Plane.Site L E (ZMod M)) (hp : ∀ x, (site x).pos = pos M x)
    (hd : good d) {S : Finset (Grid n)} (hs : S ⊆ (line x d).erase x) :
    Nonempty (LowRole.Chart site x S (n/ht d)) := by
  have hm {y} (hy : y ∈ S) := mem_erase.mp (hs hy)
  refine ⟨vec M d, vec_ne hd, idx x d, (index_inj x d).mono ?_, ?_, ?_⟩
  · exact fun _ hy => (hm hy).2
  · exact fun _ hy => ⟨index_ne (hm hy).2 (hm hy).1, short hd (hm hy).2⟩
  · intro y hy
    rw [hp,hp]
    exact displacement M (spec (hm hy).2)

end NTL157.GridLine

#print axioms NTL157.GridLine.line_eq
#print axioms NTL157.GridLine.index_inj
#print axioms NTL157.GridLine.length
#print axioms NTL157.GridLine.displacement
#print axioms NTL157.GridLine.chart
