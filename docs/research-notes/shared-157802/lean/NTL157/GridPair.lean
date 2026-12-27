import NTL157.GridLine

/-!
# A primitive step for every line through a pair

For the two axes take the positive unit vector. Otherwise remove the
signed gcd. Bézout coefficients then recover an integer parameter for
every third point on this line, including either endpoint.
-/

set_option autoImplicit false

namespace NTL157.GridLine

open NoThreeLine

variable {n : ℕ} {x y z : Grid n}

/-- Every distinct pair lies on a line with a good signed direction. -/
theorem pair (h : x ≠ y) :
    ∃ d : Dir, good d ∧ ∃ j : ℤ, j ≠ 0 ∧ step d x y j := by
  let u := (y.1.val : ℤ) - x.1.val
  let v := (y.2.val : ℤ) - x.2.val
  by_cases hu : u = 0
  · have hv : v ≠ 0 := by
      intro hv
      apply h
      unfold u at hu
      unfold v at hv
      exact Prod.ext (Fin.ext (by omega)) (Fin.ext (by omega))
    refine ⟨(0,1), ⟨⟨0,1,by norm_num⟩, Or.inl (by decide)⟩, v, hv, ?_⟩
    change u = v*0 ∧ v = v*1
    simp [hu]
  by_cases hv : v = 0
  · refine ⟨(1,0), ⟨⟨1,0,by norm_num⟩, Or.inr ⟨rfl, by decide⟩⟩, u, hu, ?_⟩
    change u = u*1 ∧ v = u*0
    simp [hv]
  obtain ⟨g,a,b,ha,hb,hpos,hcop,_⟩ :=
    Factors.oriented (Int.natAbs_pos.mpr hu) (Int.natAbs_pos.mpr hv)
  have hg : g ≠ 0 := by intro he; exact hu (by rw [ha, he, zero_mul])
  exact ⟨(a,b), ⟨hcop, Or.inl hpos⟩, g, hg, ha, hb⟩

/-- A nonzero step fixes the line. The parameter for the next point is
integral because the two components of the direction are coprime. -/
theorem step_of_area {d : Dir} {j : ℤ} (hd : good d) (hj : j ≠ 0)
    (hxy : step d x y j) (ha : orientedArea x y z = 0) :
    ∃ k : ℤ, step d x z k := by
  obtain ⟨a,b,hab⟩ := hd.1
  let u := (z.1.val : ℤ) - x.1.val
  let v := (z.2.val : ℤ) - x.2.val
  have he : d.1*v = d.2*u := by
    apply mul_left_cancel₀ hj
    rw [orientedArea, hxy.1, hxy.2, mul_assoc, mul_assoc] at ha
    exact sub_eq_zero.mp ha
  refine ⟨a*u + b*v, ?_⟩
  change u = (a*u + b*v)*d.1 ∧ v = (a*u + b*v)*d.2
  constructor
  · calc
      u = (a*d.1 + b*d.2)*u := by rw [hab, one_mul]
      _ = _ := by rw [add_mul, mul_assoc b, ← he]; ring
  · calc
      v = (a*d.1 + b*d.2)*v := by rw [hab, one_mul]
      _ = _ := by rw [add_mul, mul_assoc a, he]; ring

/-- A collinear triple with a distinct first pair shares one integer
direction. The third point may repeat either point of the pair. -/
theorem triple (h : x ≠ y) (ha : orientedArea x y z = 0) :
    ∃ d : Dir, good d ∧ (∃ j : ℤ, j ≠ 0 ∧ step d x y j) ∧ ∃ k : ℤ, step d x z k := by
  obtain ⟨d, hd, j, hj, hxy⟩ := pair h
  exact ⟨d, hd, ⟨j, hj, hxy⟩, step_of_area hd hj hxy ha⟩

#print axioms pair
#print axioms step_of_area
#print axioms triple

end NTL157.GridLine
