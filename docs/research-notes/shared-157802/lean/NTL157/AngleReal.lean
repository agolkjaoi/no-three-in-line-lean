import NTL157.AngleRealSheet
import NTL157.AngleReach

/-! The signed radial index in a primitive chart lands exactly at the
predecessor centre. A region need only cover these centres. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Angle
open Tune NoThreeLine GridLine Finset

variable {n u : ℕ} {x y : Grid n} {c : Chart}

private theorem step_centre {p q : Fin n} {j r : ℤ} (h : (q.val:ℤ) - p.val = j*r) :
    centre p + (j:ℝ)/n*r = centre q := by
  have he : (q.val:ℝ) - p.val = (j:ℝ)*r := by exact_mod_cast h
  unfold centre
  rw [div_mul_eq_mul_div, ← add_div]
  exact congrArg (fun z : ℝ => z/n) (by linarith only [he])

theorem point_ray {k : Index} (hk : k ∈ slopes n) {j : ℤ} (hy : step (ray c k) x y j) :
    point x c (slope k) (↑(j*(k.1:ℤ)) / (n:ℝ)) = (centre y.1, centre y.2) := by
  have hp : 0 < (k.1:ℝ) := Nat.cast_pos.mpr (mem_slopes.mp hk).1
  have hn : 0 < (n:ℝ) := Nat.cast_pos.mpr (Nat.zero_lt_of_lt x.1.isLt)
  rw [← step_centre hy.1, ← step_centre hy.2]
  rcases c with ⟨a,b⟩
  cases a <;> cases b <;> apply Prod.ext <;> simp [point,ray,slope] <;> field_simp

theorem Region.reaches {p : Picture n} {v : Pieces u} {i : Fin u} (r : Region x c)
    (h : ∀ y ∈ p.sites, v.region i y → earlier p.phase p.value y x →
      (centre y.1, centre y.2) ∈ r.set) : Reaches p v x c i r.sheet := by
  classical
  intro k hk y hy
  obtain ⟨hy',hi⟩ := mem_filter.mp hy
  obtain ⟨hl,hsite,he⟩ := mem_filter.mp hy'
  have hm := point_ray hk (spec (mem_erase.mp hl).2)
  change point x c (slope k) (↑(idx x (ray c k) y * (k.1:ℤ)) / (n:ℝ)) ∈ r.set
  rw [hm]
  exact h y hsite hi he

end NTL157.Angle

#print axioms NTL157.Angle.point_ray
#print axioms NTL157.Angle.Region.reaches
