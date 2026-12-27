import NTL157.Target
import NTL157.Factors
import NTL157.Slope
import Mathlib.Data.Int.Interval
import Mathlib.Data.Finset.Prod

/-! Integer lines on the finite grid. The sign convention includes both axes. -/
set_option autoImplicit false
namespace NTL157.GridLine
open NoThreeLine Finset
open scoped Classical

abbrev Dir := ℤ × ℤ
def ht (d : Dir) := max d.1.natAbs d.2.natAbs
def good (d : Dir) := IsCoprime d.1 d.2 ∧ (0 < d.2 ∨ (d.2 = 0 ∧ 0 < d.1))
def vec (M : ℕ) (d : Dir) : ZMod M × ZMod M := (d.1,d.2)
def pos {n : ℕ} (M : ℕ) (x : Grid n) : ZMod M × ZMod M := (x.1.val,x.2.val)

def step {n : ℕ} (d : Dir) (x y : Grid n) (j : ℤ) :=
  (y.1.val:ℤ) - x.1.val = j*d.1 ∧ (y.2.val:ℤ) - x.2.val = j*d.2

noncomputable def shell (h : ℕ) : Finset Dir :=
  let s := Icc (-(h:ℤ)) (h:ℤ)
  (s ×ˢ s).filter fun d => good d ∧ ht d = h

theorem ht_pos {d : Dir} (hd : good d) : 0 < ht d := by
  unfold ht
  rcases hd.2 with h|h <;> omega

theorem mem_shell {h : ℕ} {d : Dir} : d ∈ shell h ↔ good d ∧ ht d = h := by
  simp only [shell, mem_filter, mem_product, mem_Icc]
  refine ⟨fun h => h.2, fun h => ⟨?_,h⟩⟩
  unfold ht at h
  omega

theorem vec_ne {d : Dir} {M : ℕ} [Fact M.Prime] (hd : good d) : vec M d ≠ 0 := by
  obtain ⟨a,b,hab⟩ := hd.1
  intro h
  have h1 : (d.1:ZMod M) = 0 := congrArg Prod.fst h
  have h2 : (d.2:ZMod M) = 0 := congrArg Prod.snd h
  have he : (a:ZMod M)*d.1 + (b:ZMod M)*d.2 = 1 := by
    rw [← Int.cast_mul, ← Int.cast_mul, ← Int.cast_add, hab, Int.cast_one]
  simp [h1,h2] at he

end NTL157.GridLine

#print axioms NTL157.GridLine.mem_shell
#print axioms NTL157.GridLine.ht_pos
#print axioms NTL157.GridLine.vec_ne
