import NTL157.KnotLoad
import NTL157.KnotAxes

/-! Certification of all low-height directions. On a non-axis line the
vertical coordinate traverses the overlap at constant speed 160 b k. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Knot
open Tune NoThreeLine GridLine Finset

def Valid (b k : ℕ) := 0 < b ∧ b ≤ 4 ∧ 0 < k ∧ k ≤ 4 ∧ b.Coprime k

private theorem oblique (a : Density) {rev : Bool} {b k : ℕ} {d : Dir}
    (hb : 0 < b) (hk : 0 < k) (ht : Tested a rev b k)
    (hx : d.1 = if rev then (b:ℤ) else -(b:ℤ)) (hy : d.2 = (k:ℤ)) (x y : ℝ) :
    ∃ v : Grid 160 → ℝ, (∀ i, spans x y d i (v i)) ∧ ∑ i, v i * a.g i ≤ 2 - 1/10000 := by
  have hp : 0 < 160*(b:ℝ)*k := by positivity
  let z := project rev b k x y
  refine ⟨fun i => overlap b k (z-base rev b k i) / (160*(b:ℝ)*k),?_,?_⟩
  · intro i
    refine ⟨div_nonneg (le_max_left _ _) hp.le,?_⟩
    intro s t hs ht'
    have hs' := (param_bounds hx hy x y s hs).1
    have hu := (param_bounds hx hy x y t ht').2
    apply (le_div_iff₀ hp).mpr
    refine le_trans ?_ (le_max_right _ _)
    calc
      _ = ord b i (y+t*d.2) - ord b i (y+s*d.2) := by
        rw [hy,Int.cast_natCast]
        unfold ord
        ring
      _ ≤ _ := sub_le_sub hu hs'
  · apply le_of_mul_le_mul_left _ hp
    rw [mul_sum]
    refine le_trans (le_of_eq ?_) (cost_bound a ht z)
    refine sum_congr rfl fun i _ => ?_
    rw [← mul_assoc, mul_div_cancel₀ _ hp.ne']

theorem all_chords (a : Density) (ha : Axes a)
    (ht : ∀ rev b k, Valid b k → Tested a rev b k) : a.Chords := by
  intro d hd x y
  by_cases h : d.1 = 0 ∨ d.2 = 0
  · exact axes a ha d hd h x y
  obtain ⟨⟨hc,hs⟩,_,hh⟩ := mem_dirs.mp hd
  rw [Int.isCoprime_iff_gcd_eq_one,Int.gcd_def,← Nat.coprime_iff_gcd_eq_one] at hc
  rw [GridLine.ht, max_le_iff] at hh
  have hv : Valid d.1.natAbs d.2.natAbs := ⟨by omega,hh.1,by omega,hh.2,hc⟩
  refine oblique a hv.1 hv.2.2.1 (ht (decide (0 < d.1)) _ _ hv) ?_ ?_ x y
  · split <;> simp_all only [decide_eq_true_eq] <;> omega
  · omega

end NTL157.Knot

#print axioms NTL157.Knot.all_chords
