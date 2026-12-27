import NTL157.KnotLoad
import NTL157.KnotAxes

/-! Transfer the integer pixel checks to the real density and chord
tests. Each raw entry is in trillionths of a density unit. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Knot
open NoThreeLine Finset

abbrev Raw := Grid 160 → ℕ

def limit : ℕ := 319984000000000
def mass : ℕ := 40397312000256090

def observed (g : Raw) (rev : Bool) (b k q : ℕ) :=
  ∑ i, ticks b k q (base rev b k i) * g i

private theorem scaled_sum {ι : Type} [Fintype ι] (f : ι → ℕ) :
    (∑ i, (f i:ℝ)/1000000000000) = ((∑ i, f i:ℕ):ℝ)/1000000000000 := by
  simp only [Nat.cast_sum,div_eq_mul_inv,sum_mul]

variable (g : Raw) (hg : ∀ i, g i ≤ 9000000000000) (hm : mass ≤ ∑ i, g i)

def density : Tune.Density where
  g i := (g i:ℝ)/1000000000000
  nonneg i := div_nonneg (Nat.cast_nonneg (g i)) (by norm_num)
  upper i := by
    have hi : (g i:ℝ) ≤ 9000000000000 := by exact_mod_cast hg i
    linarith only [hi]
  total := by
    rw [scaled_sum]
    exact (show tableMass*25600 ≤ (mass:ℝ)/1000000000000 by norm_num [mass,tableMass]).trans
      (div_le_div_of_nonneg_right (Nat.cast_le.mpr hm) (by norm_num))

private theorem scaled_axis (f : Fin 160 → ℕ) (h : (∑ j, f j) ≤ limit) :
    (∑ j, (f j:ℝ)/1000000000000) ≤ 160*(2-1/10000) := by
  rw [scaled_sum]
  exact (div_le_div_of_nonneg_right (Nat.cast_le.mpr h) (by norm_num)).trans
    (by norm_num [limit])

theorem integer_axes (h₁ : ∀ i, (∑ j, g (i,j)) ≤ limit)
    (h₂ : ∀ j, (∑ i, g (i,j)) ≤ limit) : Axes (density g hg hm) :=
  ⟨fun i => scaled_axis (fun j => g (i,j)) (h₁ i),
   fun j => scaled_axis (fun i => g (i,j)) (h₂ j)⟩

theorem integer_test (rev : Bool) (b k : ℕ)
    (h : ∀ q < 160*(b+k), observed g rev b k q ≤ limit*b*k) :
    Tested (density g hg hm) rev b k := by
  intro q hq
  have hh : (observed g rev b k q:ℝ) ≤ (limit:ℝ)*b*k := by exact_mod_cast h q hq
  calc
    _ = (observed g rev b k q:ℝ)/1000000000000 := by
      simp only [density,observed,Nat.cast_sum,Nat.cast_mul,div_eq_mul_inv,sum_mul,mul_assoc]
    _ ≤ ((limit:ℝ)*b*k)/1000000000000 :=
      div_le_div_of_nonneg_right hh (by norm_num)
    _ = _ := by norm_num [limit]; ring

end NTL157.Knot

#print axioms NTL157.Knot.density
#print axioms NTL157.Knot.integer_axes
#print axioms NTL157.Knot.integer_test
