import NTL157.NodePanel

/-! The denominator sign is fixed across one open interval. Its positive
scale k clears slope denominators and τ converts radial ticks to lengths. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Node
open Tune NoThreeLine GridLine Finset
open scoped Classical

open Angle Knot Mirror Fold GridLine.Design

theorem roof_cap {a b k τ sign u s L R : ℝ} {p P : Wts} {E : Sheet} {w : Wts}
    (hw : Simplex w) (hu : 0 < u) (hu' : u < 1)
    (ha : 0 ≤ a) (hb : 0 ≤ b) (hs : 0 < a+b)
    (hk : 0 < k) (ht : 0 < τ) (hsgn : sign * sign = 1)
    (he : a = k * (sign * L)) (hf : b = k * (sign * R))
    (hp : ∀ i, (k*τ)*P i ≤ p i)
    (h : ∀ i, Roof a b (p i) (E i 0) (E i 1))
    (hray : mix u L R * s ≤ blend w P) :
    sign*s ≤ surface w u E / τ := by
  have hh : mix u a b = k * (sign * mix u L R) := by rw [he,hf]; unfold mix; ring
  apply (le_div_iff₀ ht).mpr
  apply le_of_mul_le_mul_left _ (mix_pos ha hb hs hu hu')
  calc
    mix u a b * (sign*s*τ) = (k*τ)*(mix u L R * s) := by
      rw [hh]
      calc
        _ = sign*sign*((k*τ)*(mix u L R * s)) := by ring
        _ = _ := by rw [hsgn,one_mul]
    _ ≤ (k*τ)*blend w P := mul_le_mul_of_nonneg_left hray (mul_pos hk ht).le
    _ ≤ blend w p := by
      rw [← scale_blend]
      unfold blend
      exact sum_le_sum fun i _ => mul_le_mul_of_nonneg_left (hp i) (hw.1 i)
    _ ≤ _ := roof_blend ha hb hs h hw hu.le hu'.le

abbrev Signed := Fin 3 → Fin 2 → ℤ

def unscale (E : Signed) (τ : ℝ) : Sheet := fun i e => (E i e:ℝ)/τ

theorem surface_unscale (w : Wts) (u : ℝ) (E : Signed) (τ : ℝ) :
    surface w u (unscale E τ) = surface w u (fun i e => (E i e:ℝ)) / τ := by
  simp only [surface,unscale,blend,mix,div_eq_mul_inv,sum_mul,add_mul,mul_assoc]

end NTL157.Node

#print axioms NTL157.Node.roof_cap
#print axioms NTL157.Node.surface_unscale
