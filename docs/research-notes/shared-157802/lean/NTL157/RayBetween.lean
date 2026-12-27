import NTL157.RunCells

/-! Intermediate grid points along a signed ray. The affine identities
use no division and stay valid when the endpoints coincide. -/
set_option autoImplicit false
namespace NTL157.GridLine.Design
open NoThreeLine

variable {n : ℕ}

structure Between (y z t : Grid n) (l k m : ℕ) : Prop where
  fst : ((m:ℝ)-l)*t.1.val = ((m:ℝ)-k)*y.1.val + ((k:ℝ)-l)*z.1.val
  snd : ((m:ℝ)-l)*t.2.val = ((m:ℝ)-k)*y.2.val + ((k:ℝ)-l)*z.2.val

private theorem axis {x y z : Fin n} {v : ℤ} {s : Bool} {l k m : ℕ}
    (hl : l ≤ k) (hm : k ≤ m)
    (hy : (y.val:ℤ)-x.val = signed s l*v)
    (hz : (z.val:ℤ)-x.val = signed s m*v) :
    ∃ t : Fin n, (t.val:ℤ)-x.val = signed s k*v ∧
      ((m:ℝ)-l)*t.val = ((m:ℝ)-k)*y.val + ((k:ℝ)-l)*z.val := by
  let w := if s then -v else v
  have he (j : ℕ) : signed s j*v = j*w := by
    cases s <;> simp [signed,w]
  rw [he] at hy hz
  let a := (x.val:ℤ)+k*w
  have ha : 0 ≤ a ∧ a < n := by
    unfold a
    have hl' : (l:ℤ) ≤ k := Int.ofNat_le.mpr hl
    have hm' : (k:ℤ) ≤ m := Int.ofNat_le.mpr hm
    rcases le_total 0 w with hw|hw
    · have hp := mul_le_mul_of_nonneg_right hl' hw
      have hq := mul_le_mul_of_nonneg_right hm' hw
      omega
    · have hp := mul_le_mul_of_nonpos_right hl' hw
      have hq := mul_le_mul_of_nonpos_right hm' hw
      omega
  let t : Fin n := ⟨a.toNat,by omega⟩
  have ht : (t.val:ℤ) = x.val + k*w := Int.toNat_of_nonneg ha.1
  refine ⟨t,by rw [ht,he]; ring,?_⟩
  have hi : ((m:ℤ)-l)*t.val = ((m:ℤ)-k)*y.val + ((k:ℤ)-l)*z.val := by
    rw [ht,sub_eq_iff_eq_add.mp hy,sub_eq_iff_eq_add.mp hz]
    ring
  have hr := congrArg (fun u : ℤ => (u:ℝ)) hi
  push_cast at hr
  exact hr

/-- Each intermediate magnitude gives an actual board point and its
two coordinates obey the affine interpolation equations. -/
theorem between_steps {x y z : Grid n} {W : Dir} {s : Bool} {l k m : ℕ}
    (hl : l ≤ k) (hm : k ≤ m)
    (hy : step W x y (signed s l)) (hz : step W x z (signed s m)) :
    ∃ t : Grid n, step W x t (signed s k) ∧ Between y z t l k m := by
  obtain ⟨a,ha,ha'⟩ := axis hl hm hy.1 hz.1
  obtain ⟨b,hb,hb'⟩ := axis hl hm hy.2 hz.2
  exact ⟨(a,b),⟨ha,hb⟩,⟨ha',hb'⟩⟩

end NTL157.GridLine.Design

#print axioms NTL157.GridLine.Design.between_steps
